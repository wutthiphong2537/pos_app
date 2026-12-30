import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:app_config/app_config.dart';
import 'package:app_database/app_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:common/common.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' hide Column, Query;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

import '../../core/firebase/firebase_auth_session.dart';
import '../../core/firebase/firebase_initializer.dart';
import '../../core/firebase/firestore_paths.dart';
import '../../domain/entities/sync_history_entry.dart';
import '../../domain/entities/sync_log_entry.dart';
import '../../domain/entities/sync_overview.dart';
import '../../domain/laundry_cloud_service.dart';
import '../../domain/sync_service.dart';

@LazySingleton(as: SyncService)
class FirebaseSyncService implements SyncService {
  FirebaseSyncService(
    this._appConfig,
    this._syncOutboxDao,
    this._syncLogDao,
    this._syncEntityDao,
    this._categoryDao,
    this._customerDao,
    this._promotionDao,
    this._couponDao,
    this._manualDiscountSettingsDao,
    this._moneyServiceDao,
    this._saleDao,
    this._productStockByLocationDao,
    this._printProfileRepository,
    this._shelfLabelRepository,
    this._laundryCloudService,
    this._firestore,
    this._storage,
    this._auth,
    this._connectivity,
  );

  static const _maxRetries = 5;
  static const _salesSilentInterval = Duration(minutes: 5);
  static const _connectivityFlushDelay = Duration(seconds: 45);
  static const _salesSilentEntityTypes = [
    'sale',
    'sale_void',
    'customer',
    'customer_points',
    'loyalty_settings',
    'manual_discount_settings',
    'receipt_settings',
    'money_service_order',
    'product_stock',
    'product_batch',
    'product_stock_by_location',
    'coupon',
    'coupon_redemption',
  ];
  static const _salesSilentTrigger = 'sales_silent';

  final AppConfig _appConfig;
  final SyncOutboxDao _syncOutboxDao;
  final SyncLogDao _syncLogDao;
  final SyncEntityDao _syncEntityDao;
  final CategoryDao _categoryDao;
  final CustomerDao _customerDao;
  final PromotionDao _promotionDao;
  final CouponDao _couponDao;
  final ManualDiscountSettingsDao _manualDiscountSettingsDao;
  final MoneyServiceDao _moneyServiceDao;
  final SaleDao _saleDao;
  final ProductStockByLocationDao _productStockByLocationDao;
  final PrintProfileRepository _printProfileRepository;
  final ShelfLabelRepository _shelfLabelRepository;
  final LaundryCloudService _laundryCloudService;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;
  final Connectivity _connectivity;

  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  final StreamController<SyncOverview> _overviewController =
      StreamController<SyncOverview>.broadcast();
  final StreamController<void> _settingsChangedController =
      StreamController<void>.broadcast();
  final StreamController<void> _customersChangedController =
      StreamController<void>.broadcast();
  final StreamController<void> _couponsChangedController =
      StreamController<void>.broadcast();

  SyncOverview _overview = SyncOverview.initial();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  StreamSubscription<User?>? _authSub;
  final List<StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>
  _settingsSubs = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _customersSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _voidedSalesSub;
  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _couponSubs = [];
  Timer? _salesSilentTimer;
  Timer? _connectivityFlushTimer;
  bool _wasOnline = false;
  bool _isFlushing = false;
  bool _restorePushQueued = false;
  bool _settingsApplyRunning = false;
  bool _customersApplyRunning = false;
  bool _customersPullQueued = false;
  bool _couponsApplyRunning = false;
  bool _couponsPullQueued = false;
  List<QueryDocumentSnapshot<Map<String, dynamic>>>? _pendingCustomerDocs;
  final Set<String> _pendingSettingsPulls = {};

  FirestorePaths get _paths => firestorePaths(_appConfig);

  @override
  SyncStatus get currentStatus => _overview.status;

  @override
  Stream<SyncStatus> get statusStream => _statusController.stream;

  @override
  SyncOverview get currentOverview => _overview;

  @override
  Stream<SyncOverview> get overviewStream => _overviewController.stream;

  @override
  Stream<List<SyncLogEntry>> watchRecentLogs({int limit = 40}) {
    return _syncLogDao
        .watchRecent(limit: limit)
        .map((rows) => rows.map(_toLogEntry).toList(growable: false));
  }

  @override
  Stream<List<SyncHistoryEntry>> watchHistoryByBucket(
    String bucketId, {
    int limit = 100,
  }) {
    return _syncLogDao
        .watchHistoryByBucket(bucketId, limit: limit)
        .map((rows) => rows.map(_toHistoryEntry).toList(growable: false));
  }

  @override
  Stream<void> get settingsChangedStream => _settingsChangedController.stream;

  @override
  Stream<void> get customersChangedStream => _customersChangedController.stream;

  @override
  Stream<void> get couponsChangedStream => _couponsChangedController.stream;

  @override
  Future<void> start() async {
    final available = FirebaseInitializer.isAvailable;
    _overview = SyncOverview.initial(isFirebaseAvailable: available);
    if (!available) {
      _publish(_overview);
      return;
    }

    // Offline-first for master data: no auto pull. Silent push only for
    // pending sales bills every 5 minutes (foreground) + after net returns.
    _wasOnline = await _hasConnectivity();
    _connectivitySub ??= _connectivity.onConnectivityChanged.listen((_) {
      unawaited(_onConnectivityChanged());
    });
    _salesSilentTimer?.cancel();
    _salesSilentTimer = Timer.periodic(_salesSilentInterval, (_) {
      unawaited(_silentPushSalesIfNeeded());
    });
    _authSub ??= _auth.authStateChanges().listen((user) {
      unawaited(_syncLiveListenersForUser(user));
    });

    await refreshOverview();
  }

  @override
  Future<void> stop() async {
    await _connectivitySub?.cancel();
    _connectivitySub = null;
    await _authSub?.cancel();
    _authSub = null;
    await _stopLiveListeners();
    _salesSilentTimer?.cancel();
    _salesSilentTimer = null;
    _connectivityFlushTimer?.cancel();
    _connectivityFlushTimer = null;
    _publish(
      _overview.copyWith(status: SyncStatus.idle, clearSyncingBucket: true),
    );
  }

  @override
  Future<void> syncNow() => syncAll();

  @override
  Future<void> syncAll() async {
    await _runSync(entityTypes: null, bucketId: null, pull: true);
  }

  static const _saleRestoreEntityTypes = [
    'sale',
    'sale_void',
    'customer_points',
    'product_stock',
    'product_batch',
    'product_stock_by_location',
    'coupon',
    'coupon_redemption',
  ];

  @override
  Future<void> pushPending(List<String> entityTypes) async {
    if (_isFlushing) {
      _restorePushQueued = true;
      return;
    }
    await _runSync(
      entityTypes: entityTypes,
      bucketId: 'sales',
      pull: false,
      trigger: 'sale_void',
    );
  }

  @override
  Future<void> syncEntityTypes(
    List<String> entityTypes, {
    String? bucketId,
  }) async {
    // Product images: push outbox uploads/deletes only — never pull/download.
    final imagePushOnly =
        entityTypes.length == 1 && entityTypes.single == 'product_image';
    await _runSync(
      entityTypes: entityTypes,
      bucketId: bucketId,
      pull: !imagePushOnly,
    );
  }

  @override
  Future<void> refreshOverview() async {
    final online = await _hasConnectivity();
    final counts = await _syncOutboxDao.countGroupedByEntityType();
    final buckets = _buildBuckets(counts);
    final total = buckets.fold<int>(0, (acc, b) => acc + b.pendingCount);

    var status = _overview.status;
    if (status != SyncStatus.syncing) {
      if (!online) {
        status = total > 0 ? SyncStatus.pending : SyncStatus.synced;
      } else if (total > 0) {
        status = SyncStatus.pending;
      } else if (status == SyncStatus.error) {
        // keep error until next successful sync
      } else {
        status = SyncStatus.synced;
      }
    }

    _publish(
      _overview.copyWith(
        status: status,
        isOnline: online,
        isFirebaseAvailable: FirebaseInitializer.isAvailable,
        totalPending: total,
        buckets: buckets,
        lastErrorMessage: online
            ? _overview.lastErrorMessage
            : 'เชื่อมต่ออินเทอร์เน็ตไม่ได้',
        clearError: online && _overview.status != SyncStatus.error,
      ),
    );
  }

  Future<void> _onConnectivityChanged() async {
    await refreshOverview();
    final online = await _hasConnectivity();
    final cameOnline = online && !_wasOnline;
    _wasOnline = online;
    if (!cameOnline) {
      _connectivityFlushTimer?.cancel();
      _connectivityFlushTimer = null;
      return;
    }
    _connectivityFlushTimer?.cancel();
    _connectivityFlushTimer = Timer(_connectivityFlushDelay, () {
      unawaited(_silentPushSalesIfNeeded());
    });
  }

  Future<void> _silentPushSalesIfNeeded() async {
    if (_isFlushing || !FirebaseInitializer.isAvailable) {
      return;
    }
    if (!await _hasConnectivity()) {
      return;
    }
    await _runSync(
      entityTypes: _salesSilentEntityTypes,
      bucketId: 'sales',
      pull: false,
      trigger: _salesSilentTrigger,
    );
  }

  Future<void> _runSync({
    required List<String>? entityTypes,
    required String? bucketId,
    required bool pull,
    String? trigger,
  }) async {
    if (_isFlushing || !FirebaseInitializer.isAvailable) {
      if (_isFlushing && trigger == 'sale_void') {
        _restorePushQueued = true;
      }
      await refreshOverview();
      return;
    }

    if (!await _hasConnectivity()) {
      await refreshOverview();
      _publish(
        _overview.copyWith(
          status: SyncStatus.pending,
          lastErrorMessage: 'ออฟไลน์ — ขายได้ตามปกติ ข้อมูลจะส่งเมื่อมีเน็ต',
        ),
      );
      return;
    }

    final authResult = await FirebaseAuthSession.requireStaffUser(_auth);
    if (!authResult.isSignedIn) {
      await refreshOverview();
      _publish(
        _overview.copyWith(
          status: SyncStatus.error,
          lastErrorMessage: _friendlyError(
            authResult.error ?? const CloudSignInRequired(),
          ),
        ),
      );
      return;
    }

    _isFlushing = true;
    final startedAt = DateTime.now();
    final logTrigger = trigger ?? bucketId ?? 'all';
    _publish(
      _overview.copyWith(
        status: SyncStatus.syncing,
        syncingBucketId: bucketId,
        clearSyncingBucket: bucketId == null,
        clearError: true,
        clearProgress: true,
      ),
    );

    _pendingHistory.clear();
    var pushedByType = <String, int>{};
    var failedCount = 0;
    try {
      final pushResult = await _pushOutbox(entityTypes: entityTypes);
      pushedByType = pushResult.pushedByType;
      failedCount = pushResult.failedCount;
      if (pull) {
        await _pullRemote(entityTypes: entityTypes);
      }
      await _applyRemoteSaleVoids(entityTypes: entityTypes);
      await _applyRemoteMoneyServiceStatuses(entityTypes: entityTypes);
      final restorePush = await _pushOutbox(
        entityTypes: _saleRestoreEntityTypes,
      );
      pushedByType = {...pushedByType, ...restorePush.pushedByType};
      failedCount += restorePush.failedCount;
      final counts = await _syncOutboxDao.countGroupedByEntityType();
      final buckets = _buildBuckets(counts);
      final total = buckets.fold<int>(0, (acc, b) => acc + b.pendingCount);
      final finishedAt = DateTime.now();
      // Publish first so the UI leaves loading even if logging fails/hangs.
      _publish(
        SyncOverview(
          status: total > 0 ? SyncStatus.pending : SyncStatus.synced,
          isOnline: true,
          isFirebaseAvailable: true,
          totalPending: total,
          buckets: buckets,
          lastSyncedAt: finishedAt,
        ),
      );
      await _recordSyncLog(
        startedAt: startedAt,
        finishedAt: finishedAt,
        trigger: logTrigger,
        didPull: pull,
        status: 'success',
        pushedByType: pushedByType,
        failedCount: failedCount,
      );
    } on Object catch (error) {
      final counts = await _syncOutboxDao.countGroupedByEntityType();
      final buckets = _buildBuckets(counts);
      final total = buckets.fold<int>(0, (acc, b) => acc + b.pendingCount);
      final message = _friendlyError(error);
      final finishedAt = DateTime.now();
      _publish(
        SyncOverview(
          status: SyncStatus.error,
          isOnline: await _hasConnectivity(),
          isFirebaseAvailable: true,
          totalPending: total,
          buckets: buckets,
          lastSyncedAt: _overview.lastSyncedAt,
          lastErrorMessage: message,
        ),
      );
      await _recordSyncLog(
        startedAt: startedAt,
        finishedAt: finishedAt,
        trigger: logTrigger,
        didPull: pull,
        status: 'failure',
        pushedByType: pushedByType,
        failedCount: failedCount,
        errorMessage: message,
      );
    } finally {
      await _flushPendingHistory();
      _isFlushing = false;
      if (_restorePushQueued) {
        _restorePushQueued = false;
        unawaited(pushPending(_saleRestoreEntityTypes));
      }
      // Safety net: never leave the UI stuck on "syncing".
      if (_overview.status == SyncStatus.syncing) {
        final counts = await _syncOutboxDao.countGroupedByEntityType();
        final buckets = _buildBuckets(counts);
        final total = buckets.fold<int>(0, (acc, b) => acc + b.pendingCount);
        _publish(
          SyncOverview(
            status: total > 0 ? SyncStatus.pending : SyncStatus.synced,
            isOnline: await _hasConnectivity(),
            isFirebaseAvailable: true,
            totalPending: total,
            buckets: buckets,
            lastSyncedAt: _overview.lastSyncedAt ?? DateTime.now(),
          ),
        );
      }
    }
  }

  Future<void> _recordSyncLog({
    required DateTime startedAt,
    required DateTime finishedAt,
    required String trigger,
    required bool didPull,
    required String status,
    required Map<String, int> pushedByType,
    required int failedCount,
    String? errorMessage,
  }) async {
    try {
      await _syncLogDao.insertLog(
        SyncLogsCompanion.insert(
          id: finishedAt.microsecondsSinceEpoch.toString(),
          startedAt: startedAt,
          finishedAt: finishedAt,
          trigger: trigger,
          didPull: Value(didPull),
          status: status,
          pushedSummaryJson: jsonEncode(pushedByType),
          failedCount: Value(failedCount),
          errorMessage: Value(errorMessage),
        ),
      );
    } on Object {
      // Logging must never block or revert sync UI state.
    }
  }

  SyncLogEntry _toLogEntry(SyncLog row) {
    Map<String, int> pushed = const {};
    try {
      final decoded = jsonDecode(row.pushedSummaryJson);
      if (decoded is Map) {
        pushed = {
          for (final entry in decoded.entries)
            entry.key.toString(): (entry.value as num).toInt(),
        };
      }
    } on Object {
      pushed = const {};
    }
    return SyncLogEntry(
      id: row.id,
      startedAt: row.startedAt,
      finishedAt: row.finishedAt,
      trigger: row.trigger,
      didPull: row.didPull,
      status: row.status,
      pushedByType: pushed,
      failedCount: row.failedCount,
      errorMessage: row.errorMessage,
    );
  }

  final List<SyncHistoryItemsCompanion> _pendingHistory = [];
  int _historySeq = 0;

  void _reportProgress(String bucketId, int processed, int total) {
    if (processed > 0 && processed < total && processed % 5 != 0) {
      return;
    }
    _publish(
      _overview.copyWith(
        progress: SyncBucketProgress(
          bucketId: bucketId,
          processed: processed,
          total: total,
        ),
      ),
    );
  }

  SyncHistoryEntry _toHistoryEntry(SyncHistoryItem row) {
    return SyncHistoryEntry(
      id: row.id,
      bucketId: row.bucketId,
      entityType: row.entityType,
      entityId: row.entityId,
      title: row.title,
      subtitle: row.subtitle,
      direction: row.direction,
      status: row.status,
      errorMessage: row.errorMessage,
      syncedAt: row.syncedAt,
    );
  }

  static String _bucketIdForEntityType(String entityType) =>
      switch (entityType) {
        'product' ||
        'product_stock' ||
        'product_batch' ||
        'product_stock_by_location' ||
        'product_location_assignment' => 'products',
        'category' => 'categories',
        'storage_location' => 'storageLocations',
        'sale' || 'sale_void' => 'sales',
        'money_service_order' || 'money_service_settings' => 'moneyServices',
        'customer' ||
        'customer_points' ||
        'loyalty_settings' ||
        'manual_discount_settings' ||
        'promotion' => 'customers',
        'coupon' || 'coupon_redemption' => 'coupons',
        'receipt_settings' => 'settings',
        'product_image' => 'productImages',
        _ => 'products',
      };

  void _addHistoryItem({
    required String entityType,
    required String entityId,
    required String title,
    String? subtitle,
    required String direction,
    String status = 'success',
    String? errorMessage,
  }) {
    final now = DateTime.now();
    _historySeq += 1;
    _pendingHistory.add(
      SyncHistoryItemsCompanion.insert(
        id: '${now.microsecondsSinceEpoch}_$_historySeq',
        bucketId: _bucketIdForEntityType(entityType),
        entityType: entityType,
        entityId: entityId,
        title: title,
        subtitle: Value(subtitle),
        direction: direction,
        status: status,
        errorMessage: Value(errorMessage),
        syncedAt: now,
      ),
    );
  }

  Future<void> _flushPendingHistory() async {
    if (_pendingHistory.isEmpty) return;
    final batch = List<SyncHistoryItemsCompanion>.from(_pendingHistory);
    _pendingHistory.clear();
    try {
      await _syncLogDao.insertHistoryItems(batch);
    } on Object {
      // Local history must never break sync.
    }
  }

  Future<(String, String?)> _resolveEntityLabel(
    String entityType,
    String entityId,
  ) async {
    try {
      switch (entityType) {
        case 'product':
        case 'product_stock':
        case 'product_image':
          final product = await _syncEntityDao.findProduct(entityId);
          if (product != null) {
            return (
              product.name,
              '฿${product.price.toStringAsFixed(2)} · สต็อก ${product.stock}',
            );
          }
        case 'category':
          final category = await _categoryDao.findById(entityId);
          if (category != null) {
            return (category.name, null);
          }
        case 'storage_location':
          final location = await _syncEntityDao.findStorageLocation(entityId);
          if (location != null) {
            return (location.name, location.code);
          }
        case 'sale':
        case 'sale_void':
          final sale = await _syncEntityDao.findSale(entityId);
          if (sale != null) {
            return (
              'บิล #${sale.id.length > 8 ? sale.id.substring(0, 8) : sale.id}',
              '฿${sale.totalAmount.toStringAsFixed(2)}',
            );
          }
        case 'customer':
          final customer = await _customerDao.findById(entityId);
          if (customer != null) {
            return (customer.name, customer.code);
          }
        case 'money_service_order':
          final order = await _moneyServiceDao.findOrderById(entityId);
          if (order != null) {
            return (
              order.orderNo,
              '฿${(order.totalSatang / 100).toStringAsFixed(2)}',
            );
          }
        case 'receipt_settings':
          return ('ตั้งค่าใบเสร็จ', null);
        case 'loyalty_settings':
          return ('ตั้งค่าแต้มสมาชิก', null);
        case 'manual_discount_settings':
          return ('ตั้งค่าลดมือแคชเชียร์', null);
        case 'coupon':
          return (entityId, 'คูปอง');
        case 'coupon_redemption':
          final redemption = await _couponDao.findRedemption(entityId);
          if (redemption != null) {
            return (redemption.code, redemption.kind);
          }
      }
    } on Object {
      // Fall back to entityId.
    }
    return (entityId, null);
  }

  List<SyncEntityBucket> _buildBuckets(Map<String, int> counts) {
    return [
      for (final template in SyncOverview.emptyBuckets)
        SyncEntityBucket(
          id: template.id,
          label: template.label,
          entityTypes: template.entityTypes,
          pendingCount: template.entityTypes.fold<int>(
            0,
            (acc, type) => acc + (counts[type] ?? 0),
          ),
        ),
    ];
  }

  String _friendlyError(Object error) {
    if (error is CloudSignInRequired) {
      return 'ยังไม่ได้เข้าสู่ระบบบัญชีคลาวด์ — เข้าสู่ระบบด้วยอีเมลพนักงานที่หน้าเข้าแอป';
    }
    final text = error.toString();
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('Network is unreachable') ||
        text.contains('Connection refused') ||
        text.contains('network-request-failed') ||
        text.contains('Network error')) {
      return 'เชื่อมต่ออินเทอร์เน็ตไม่ได้';
    }
    if (text.contains('PERMISSION_DENIED')) {
      return 'ไม่มีสิทธิ์เขียน Firebase — บัญชีต้องเป็นพนักงานที่เปิดใช้งาน และต้อง deploy rules ล่าสุด';
    }
    return 'ซิงค์ไม่สำเร็จ ลองใหม่อีกครั้ง';
  }

  Future<bool> _hasConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<_PushResult> _pushOutbox({List<String>? entityTypes}) async {
    final entries = await _syncOutboxDao.getPending(
      limit: 200,
      entityTypes: entityTypes,
    );
    final pushedByType = <String, int>{};
    var failedCount = 0;
    var processed = 0;
    for (final entry in entries) {
      processed++;
      _reportProgress(
        _bucketIdForEntityType(entry.entityType),
        processed,
        entries.length,
      );
      if (entry.retryCount >= _maxRetries) {
        failedCount++;
        continue;
      }

      try {
        switch (entry.entityType) {
          case 'sale':
          case 'sale_void':
            await _pushSale(entry.entityId);
          case 'product':
            await _pushProduct(entry.entityId);
          case 'product_stock':
            await _pushProductStock(entry.entityId);
          case 'product_image':
            await _pushProductImage(entry);
          case 'category':
            await _pushCategory(entry.entityId);
          case 'product_batch':
            await _pushProductBatch(entry.entityId);
          case 'storage_location':
            await _pushStorageLocation(entry);
          case 'product_stock_by_location':
            await _pushProductStockByLocation(entry.entityId);
          case 'product_location_assignment':
            await _pushProductLocationAssignment(entry);
          case 'customer':
            await _pushCustomer(entry.entityId);
          case 'customer_points':
            await _pushCustomerPoints(entry);
          case 'coupon':
            await _pushCoupon(entry.entityId);
          case 'coupon_redemption':
            await _pushCouponRedemption(entry.entityId);
          case 'loyalty_settings':
            await _pushLoyaltySettings();
          case 'manual_discount_settings':
            await _pushManualDiscountSettings();
          case 'receipt_settings':
            // Web is the single writer for receipt profiles; drop legacy outbox rows.
            break;
          case 'money_service_order':
            await _pushMoneyServiceOrder(entry.entityId);
          default:
            // Unknown type — drop to avoid blocking the queue forever.
            break;
        }
        await _syncOutboxDao.deleteById(entry.id);
        pushedByType.update(
          entry.entityType,
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        final (title, subtitle) = await _resolveEntityLabel(
          entry.entityType,
          entry.entityId,
        );
        _addHistoryItem(
          entityType: entry.entityType,
          entityId: entry.entityId,
          title: title,
          subtitle: subtitle,
          direction: 'push',
        );
      } on Object catch (error) {
        failedCount++;
        await _syncOutboxDao.recordFailure(entry.id, error.toString());
        final (title, subtitle) = await _resolveEntityLabel(
          entry.entityType,
          entry.entityId,
        );
        _addHistoryItem(
          entityType: entry.entityType,
          entityId: entry.entityId,
          title: title,
          subtitle: subtitle,
          direction: 'push',
          status: 'failure',
          errorMessage: error.toString(),
        );
      }
    }
    return _PushResult(pushedByType: pushedByType, failedCount: failedCount);
  }

  Future<void> _pushSale(String saleId) async {
    final sale = await _syncEntityDao.findSale(saleId);
    if (sale == null) {
      return;
    }

    final remote = await _firestore.doc(_paths.saleDoc(saleId)).get();
    final remoteStatus = remote.data()?['status'] as String?;
    if (remoteStatus == 'voided' && sale.status != 'voided') {
      await _applyLocalVoidFromRemote(saleId);
      return;
    }

    final items = await _syncEntityDao.findSaleItems(saleId);
    await _firestore.doc(_paths.saleDoc(saleId)).set({
      'id': sale.id,
      'totalAmount': sale.totalAmount,
      'cashReceived': sale.cashReceived,
      'changeAmount': sale.changeAmount,
      'paymentMethod': sale.paymentMethod,
      'status': sale.status,
      'customerId': sale.customerId,
      'customerCode': sale.customerCode,
      'customerName': sale.customerName,
      'pointsRedeemed': sale.pointsRedeemed,
      'pointsEarned': sale.pointsEarned,
      'pointsDiscount': sale.pointsDiscount,
      'earnBahtPerPoint': sale.earnBahtPerPoint,
      'redeemBahtPerPoint': sale.redeemBahtPerPoint,
      'customerGroup': sale.customerGroup,
      'promoDiscount': sale.promoDiscount,
      'lineManualDiscount': sale.lineManualDiscount,
      'billManualDiscount': sale.billManualDiscount,
      'manualDiscount': sale.manualDiscount,
      'billManualDiscountReason': sale.billManualDiscountReason,
      'manualDiscountApprovedByUid': sale.manualDiscountApprovedByUid,
      'manualDiscountApprovedByName': sale.manualDiscountApprovedByName,
      'couponCode': sale.couponCode,
      'couponCampaignId': sale.couponCampaignId,
      'couponName': sale.couponName,
      'couponDiscount': sale.couponDiscount,
      'receiptCouponCode': sale.receiptCouponCode,
      'laundry': _decodeLaundry(sale.laundryJson),
      'subtotalAmount': sale.subtotalAmount > 0
          ? sale.subtotalAmount
          : sale.totalAmount +
                sale.promoDiscount +
                sale.couponDiscount +
                sale.manualDiscount +
                sale.pointsDiscount,
      'appliedPromotions': _decodeAppliedPromotions(sale.appliedPromotionsJson),
      'createdAt': Timestamp.fromDate(sale.createdAt),
      'syncedAt': FieldValue.serverTimestamp(),
      'items': items
          .map(
            (item) => {
              'id': item.id,
              'productId': item.productId,
              'productName': item.productName,
              'barcode': item.barcode,
              'unitPrice': item.unitPrice,
              'quantity': item.quantity,
              'subtotal': item.subtotal,
              'manualDiscount': item.manualDiscount,
              'manualDiscountReason': item.manualDiscountReason,
              'manualDiscountKind': item.manualDiscountKind,
              'manualDiscountValue': item.manualDiscountValue,
            },
          )
          .toList(),
    });

    // ยกเลิกบิล → ลบ JV ที่ดึงจากเอกสารนี้แล้ว (sale_{id}) เพื่อไม่ค้างใน GL
    if (sale.status == 'voided') {
      await _firestore.doc(_paths.journalEntryDoc('sale', saleId)).delete();
    }

    await _syncEntityDao.markSaleSynced(saleId);
    final customerId = sale.customerId;
    if (customerId != null && customerId.isNotEmpty) {
      try {
        await _laundryCloudService.reconcileSale(saleId);
        await _laundryCloudService.pullCards(customerId);
      } on Object {
        // Cards refresh on the next sync.
      }
    }
  }

  Future<void> _pushProduct(String productId) async {
    final product = await _syncEntityDao.findProduct(productId);
    if (product == null) {
      return;
    }

    await _firestore
        .doc(_paths.productDoc(productId))
        .set(_productToFirestore(product), SetOptions(merge: true));
    await _syncEntityDao.markProductSynced(productId);
  }

  /// Sales and stock adjustments only change `stock`. Writing the whole doc
  /// here would overwrite name / price edits made on the web since the last
  /// pull.
  Future<void> _pushProductStock(String productId) async {
    final product = await _syncEntityDao.findProduct(productId);
    if (product == null) {
      return;
    }

    final ref = _firestore.doc(_paths.productDoc(productId));
    try {
      await ref.update({'stock': product.stock});
    } on FirebaseException catch (error) {
      if (error.code != 'not-found') {
        rethrow;
      }
      await ref.set(_productToFirestore(product), SetOptions(merge: true));
    }

    final fullPushPending = await _syncOutboxDao.hasEntry(
      entityType: 'product',
      entityId: productId,
    );
    if (!fullPushPending) {
      await _syncEntityDao.markProductSynced(productId);
    }
  }

  Future<void> _pushCategory(String categoryId) async {
    final category = await _categoryDao.findById(categoryId);
    if (category == null) {
      return;
    }

    await _firestore.doc(_paths.categoryDoc(categoryId)).set({
      'id': category.id,
      'name': category.name,
      'sortOrder': category.sortOrder,
      'createdAt': Timestamp.fromDate(category.createdAt),
      'updatedAt': Timestamp.fromDate(category.updatedAt),
    });
  }

  Future<void> _pushProductBatch(String batchId) async {
    final batch = await _syncEntityDao.findProductBatch(batchId);
    if (batch == null) {
      return;
    }

    await _firestore
        .doc(_paths.productBatchDoc(batchId))
        .set(_batchToFirestore(batch), SetOptions(merge: true));
    await _syncEntityDao.markProductBatchSynced(batchId);
  }

  Future<void> _pushStorageLocation(SyncOutboxData entry) async {
    final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    final locationId = payload['locationId'] as String? ?? entry.entityId;
    final action = payload['action'] as String? ?? 'upsert';

    if (action == 'delete') {
      await _firestore.doc(_paths.storageLocationDoc(locationId)).delete();
      return;
    }

    final location = await _syncEntityDao.findStorageLocation(locationId);
    if (location == null) {
      return;
    }

    await _firestore.doc(_paths.storageLocationDoc(locationId)).set({
      'id': location.id,
      'code': location.code,
      'name': location.name,
      'zone': location.zone,
      'sortOrder': location.sortOrder,
      'isActive': location.isActive,
      'createdAt': Timestamp.fromDate(location.createdAt),
      'updatedAt': Timestamp.fromDate(location.updatedAt),
    }, SetOptions(merge: true));
    await _syncEntityDao.markStorageLocationSynced(locationId);
  }

  Future<void> _pushProductStockByLocation(String rowId) async {
    final row = await _syncEntityDao.findProductLocationStock(rowId);
    if (row == null) {
      return;
    }

    await _firestore.doc(_paths.productStockByLocationDoc(rowId)).set({
      'id': row.id,
      'productId': row.productId,
      'locationId': row.locationId,
      'quantity': row.quantity,
      'updatedAt': Timestamp.fromDate(row.updatedAt),
    }, SetOptions(merge: true));
    await _syncEntityDao.markProductLocationStockSynced(rowId);
  }

  Future<void> _pushProductLocationAssignment(SyncOutboxData entry) async {
    final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    final assignmentId = payload['assignmentId'] as String? ?? entry.entityId;
    final action = payload['action'] as String? ?? 'upsert';

    if (action == 'delete') {
      await _firestore
          .doc(_paths.productLocationAssignmentDoc(assignmentId))
          .delete();
      return;
    }

    final row = await _syncEntityDao.findProductLocationAssignment(
      assignmentId,
    );
    if (row == null) {
      await _firestore
          .doc(_paths.productLocationAssignmentDoc(assignmentId))
          .delete();
      return;
    }

    await _firestore
        .doc(_paths.productLocationAssignmentDoc(assignmentId))
        .set({
          'id': row.id,
          'productId': row.productId,
          'locationId': row.locationId,
          'updatedAt': Timestamp.fromDate(row.updatedAt),
        }, SetOptions(merge: true));
    await _syncEntityDao.markProductLocationAssignmentSynced(assignmentId);
  }

  Future<void> _pullStorageLocations() async {
    final snapshot = await _firestore
        .collection(_paths.storageLocationsCollection())
        .get();
    final localRows = await _syncEntityDao.getStorageLocationsEligibleForPull();
    final localById = {for (final row in localRows) row.id: row};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final local = localById[doc.id];
      if (local != null && local.syncStatus == 'pending') {
        continue;
      }

      final remoteUpdatedAt = _readDateTime(data['updatedAt']);
      if (local != null && !local.updatedAt.isBefore(remoteUpdatedAt)) {
        continue;
      }

      await _syncEntityDao.upsertStorageLocationFromRemote(
        StorageLocationsCompanion.insert(
          id: doc.id,
          code: data['code'] as String? ?? doc.id,
          name: data['name'] as String? ?? data['code'] as String? ?? doc.id,
          zone: Value(data['zone'] as String?),
          sortOrder: Value((data['sortOrder'] as num?)?.toInt() ?? 0),
          isActive: Value(data['isActive'] as bool? ?? true),
          createdAt: _readDateTime(data['createdAt']),
          updatedAt: remoteUpdatedAt,
          syncStatus: const Value('synced'),
        ),
      );
    }
  }

  Future<void> _pullProductStockByLocation() async {
    final snapshot = await _firestore
        .collection(_paths.productStockByLocationCollection())
        .get();
    final localRows = await _syncEntityDao
        .getProductLocationStockEligibleForPull();
    final localByPair = {
      for (final row in localRows)
        _locationPairKey(row.productId, row.locationId): row,
    };
    final collapsed = _collapseRemoteLocationDocs(snapshot.docs);
    final affectedProducts = <String>{};
    final keptIds = <String>{};
    final pendingPairs = <String>{};

    for (final entry in collapsed.winners.entries) {
      final doc = entry.value;
      final data = doc.data();
      final productId = data['productId'] as String;
      final locationId = data['locationId'] as String;
      final local = localByPair[entry.key];
      if (local != null && local.syncStatus == 'pending') {
        keptIds.add(local.id);
        pendingPairs.add(entry.key);
        continue;
      }
      if (await _syncEntityDao.findProduct(productId) == null ||
          await _syncEntityDao.findStorageLocation(locationId) == null) {
        if (local != null) {
          keptIds.add(local.id);
        }
        pendingPairs.add(entry.key);
        continue;
      }

      final remoteUpdatedAt = _readDateTime(data['updatedAt']);
      final localIsCurrent =
          local != null && !local.updatedAt.isBefore(remoteUpdatedAt);
      if (localIsCurrent) {
        keptIds.add(local.id);
        continue;
      }

      if (local != null && local.id != doc.id) {
        await _syncEntityDao.deleteProductLocationStock(local.id);
      }
      await _syncEntityDao.upsertProductLocationStockFromRemote(
        ProductStockByLocationCompanion.insert(
          id: doc.id,
          productId: productId,
          locationId: locationId,
          quantity: Value((data['quantity'] as num?)?.toInt() ?? 0),
          updatedAt: remoteUpdatedAt,
          syncStatus: const Value('synced'),
        ),
      );
      keptIds.add(doc.id);
      affectedProducts.add(productId);
    }

    for (final productId in affectedProducts) {
      await _productStockByLocationDao.syncProductStockFromLocations(
        productId,
        fromRemote: true,
      );
    }

    await _deleteLosingRemoteDocs(
      collectionPath: _paths.productStockByLocationCollection(),
      idsByPair: collapsed.idsByPair,
      keptIds: keptIds,
      skippedPairs: pendingPairs,
    );
  }

  Future<void> _pullProductLocationAssignments() async {
    final snapshot = await _firestore
        .collection(_paths.productLocationAssignmentsCollection())
        .get();
    final localRows = await _syncEntityDao
        .getProductLocationAssignmentsEligibleForPull();
    final localByPair = {
      for (final row in localRows)
        _locationPairKey(row.productId, row.locationId): row,
    };
    final collapsed = _collapseRemoteLocationDocs(snapshot.docs);
    final keptIds = <String>{};
    final skippedPairs = <String>{};

    for (final entry in collapsed.winners.entries) {
      final doc = entry.value;
      final data = doc.data();
      final productId = data['productId'] as String;
      final locationId = data['locationId'] as String;
      final local = localByPair[entry.key];
      if (local != null && local.syncStatus == 'pending') {
        keptIds.add(local.id);
        skippedPairs.add(entry.key);
        continue;
      }
      if (await _syncEntityDao.findProduct(productId) == null ||
          await _syncEntityDao.findStorageLocation(locationId) == null) {
        if (local != null) {
          keptIds.add(local.id);
        }
        skippedPairs.add(entry.key);
        continue;
      }

      final remoteUpdatedAt = _readDateTime(data['updatedAt']);
      final localIsCurrent =
          local != null && !local.updatedAt.isBefore(remoteUpdatedAt);
      if (localIsCurrent) {
        keptIds.add(local.id);
        continue;
      }

      if (local != null && local.id != doc.id) {
        await _syncEntityDao.deleteProductLocationAssignment(local.id);
      }
      await _syncEntityDao.upsertProductLocationAssignmentFromRemote(
        ProductLocationAssignmentsCompanion.insert(
          id: doc.id,
          productId: productId,
          locationId: locationId,
          updatedAt: remoteUpdatedAt,
          syncStatus: const Value('synced'),
        ),
      );
      keptIds.add(doc.id);
    }

    for (final local in localRows) {
      if (local.syncStatus == 'pending') {
        continue;
      }
      if (!keptIds.contains(local.id)) {
        await _syncEntityDao.deleteProductLocationAssignment(local.id);
      }
    }

    await _deleteLosingRemoteDocs(
      collectionPath: _paths.productLocationAssignmentsCollection(),
      idsByPair: collapsed.idsByPair,
      keptIds: keptIds,
      skippedPairs: skippedPairs,
    );
  }

  String _locationPairKey(String productId, String locationId) =>
      '$productId|$locationId';

  ({
    Map<String, QueryDocumentSnapshot<Map<String, dynamic>>> winners,
    Map<String, List<String>> idsByPair,
  })
  _collapseRemoteLocationDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final winners = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
    final idsByPair = <String, List<String>>{};
    for (final doc in docs) {
      final data = doc.data();
      final productId = data['productId'];
      final locationId = data['locationId'];
      if (productId is! String ||
          productId.isEmpty ||
          locationId is! String ||
          locationId.isEmpty) {
        continue;
      }
      final pair = _locationPairKey(productId, locationId);
      idsByPair.putIfAbsent(pair, () => <String>[]).add(doc.id);
      final current = winners[pair];
      if (current == null || _remoteDocIsNewer(doc, current)) {
        winners[pair] = doc;
      }
    }
    return (winners: winners, idsByPair: idsByPair);
  }

  bool _remoteDocIsNewer(
    QueryDocumentSnapshot<Map<String, dynamic>> candidate,
    QueryDocumentSnapshot<Map<String, dynamic>> current,
  ) {
    final candidateAt = _readDateTime(candidate.data()['updatedAt']);
    final currentAt = _readDateTime(current.data()['updatedAt']);
    if (candidateAt.isAfter(currentAt)) {
      return true;
    }
    if (candidateAt.isBefore(currentAt)) {
      return false;
    }
    return candidate.id.compareTo(current.id) > 0;
  }

  Future<void> _deleteLosingRemoteDocs({
    required String collectionPath,
    required Map<String, List<String>> idsByPair,
    required Set<String> keptIds,
    required Set<String> skippedPairs,
  }) async {
    for (final entry in idsByPair.entries) {
      if (skippedPairs.contains(entry.key) || entry.value.length < 2) {
        continue;
      }
      for (final id in entry.value) {
        if (keptIds.contains(id)) {
          continue;
        }
        try {
          await _firestore.doc('$collectionPath/$id').delete();
        } on Object {
          // A leftover duplicate must not fail the rest of the pull.
        }
      }
    }
  }

  Map<String, Object?> _batchToFirestore(ProductBatch batch) {
    return {
      'id': batch.id,
      'productId': batch.productId,
      'quantity': batch.quantity,
      'expiryDate': Timestamp.fromDate(batch.expiryDate),
      'receivedAt': Timestamp.fromDate(batch.receivedAt),
      'lotCode': batch.lotCode,
      'locationId': batch.locationId,
      'updatedAt': Timestamp.fromDate(batch.updatedAt),
    };
  }

  Future<void> _pullProductBatches() async {
    final snapshot = await _firestore
        .collection(_paths.productBatchesCollection())
        .get();
    final localBatches = await _syncEntityDao
        .getProductBatchesEligibleForPull();
    final localById = {for (final row in localBatches) row.id: row};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final local = localById[doc.id];
      if (local != null && local.syncStatus == 'pending') {
        continue;
      }

      final remoteUpdatedAt = _readDateTime(data['updatedAt']);
      if (local != null && !local.updatedAt.isBefore(remoteUpdatedAt)) {
        continue;
      }

      await _syncEntityDao.upsertProductBatchFromRemote(
        ProductBatchesCompanion.insert(
          id: doc.id,
          productId: data['productId'] as String,
          quantity: Value((data['quantity'] as num?)?.toInt() ?? 0),
          expiryDate: _readDateTime(data['expiryDate']),
          receivedAt: _readDateTime(data['receivedAt']),
          lotCode: Value(data['lotCode'] as String?),
          locationId: Value(data['locationId'] as String?),
          createdAt: _readDateTime(data['createdAt'] ?? data['receivedAt']),
          updatedAt: remoteUpdatedAt,
          syncStatus: const Value('synced'),
        ),
      );
    }
  }

  Future<void> _pushProductImage(SyncOutboxData entry) async {
    final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    final productId = payload['productId'] as String;
    final action = payload['action'] as String;
    final product = await _syncEntityDao.findProduct(productId);
    if (product == null) {
      return;
    }

    if (action == 'delete') {
      final storagePath = product.imageStoragePath;
      if (storagePath != null && storagePath.isNotEmpty) {
        await _storage.ref(storagePath).delete();
      }
      await _syncEntityDao.clearProductImageFields(productId);
      await _firestore.doc(_paths.productDoc(productId)).set({
        'imageStoragePath': null,
        'imageUrl': null,
        'imageUpdatedAt': null,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return;
    }

    final localPath = product.imageLocalPath;
    if (localPath == null || localPath.isEmpty) {
      return;
    }

    final file = File(localPath);
    if (!await file.exists()) {
      throw StateError('Local image not found for product $productId');
    }

    final extension = _normalizeImageExtension(p.extension(localPath));
    final storagePath = _paths.productImageStoragePath(productId, extension);
    await _storage.ref(storagePath).putFile(file);
    final downloadUrl = await _storage.ref(storagePath).getDownloadURL();
    final updatedAt = DateTime.now();

    await _syncEntityDao.updateProductImageFields(
      productId: productId,
      imageStoragePath: storagePath,
      imageUrl: downloadUrl,
      imageUpdatedAt: updatedAt,
    );

    final refreshed = await _syncEntityDao.findProduct(productId);
    if (refreshed != null) {
      await _firestore
          .doc(_paths.productDoc(productId))
          .set(_productToFirestore(refreshed), SetOptions(merge: true));
    }
  }

  /// When [entityTypes] is null, pull every master collection (sync all).
  /// Otherwise pull only collections related to the requested outbox types.
  Future<void> _pullRemote({List<String>? entityTypes}) async {
    final types = entityTypes?.toSet();
    bool include(Iterable<String> keys) =>
        types == null || keys.any(types.contains);

    if (include(const ['category'])) {
      await _pullCategories();
    }
    if (include(const ['promotion', 'category', 'product', 'customer'])) {
      await _pullPromotions();
    }
    if (include(const [
      'coupon',
      'coupon_redemption',
      'promotion',
      'customer',
    ])) {
      await _pullCoupons();
      await _pullReceiptCouponSettings();
    }
    if (include(const ['storage_location'])) {
      await _pullStorageLocations();
    }
    // Product docs: only when syncing products/stock (image bucket is push-only).
    final wantsProductDocs =
        types == null ||
        types.contains('product') ||
        types.contains('product_stock');
    if (wantsProductDocs) {
      await _pullProducts();
    }
    if (include(const ['product', 'product_stock', 'product_batch'])) {
      await _pullProductBatches();
    }
    if (include(const [
      'product',
      'product_stock',
      'product_stock_by_location',
    ])) {
      await _pullProductStockByLocation();
    }
    if (include(const ['product', 'product_location_assignment'])) {
      await _pullProductLocationAssignments();
    }
    if (include(const ['customer', 'customer_points'])) {
      await _pullCustomers();
    }
    if (include(const ['customer', 'customer_points', 'loyalty_settings'])) {
      await _pullLoyaltySettings();
    }
    if (include(const ['customer', 'sale', 'loyalty_settings'])) {
      try {
        await _laundryCloudService.pullAll();
      } on Object {
        // Keep selling with the last cached stamp cards.
      }
    }
    if (include(const ['manual_discount_settings', 'sale'])) {
      await _pullManualDiscountSettings();
    }
    if (include(const ['receipt_settings'])) {
      await _pullReceiptSettings();
      await _pullShelfLabelSettings();
    }
    if (include(const ['money_service_order', 'money_service_settings'])) {
      await _pullMoneyServiceSettings();
    }
  }

  Future<bool> _applyRemoteSaleVoids({List<String>? entityTypes}) async {
    final types = entityTypes?.toSet();
    if (types != null &&
        !types.contains('sale') &&
        !types.contains('sale_void')) {
      return false;
    }
    final snapshot = await _firestore
        .collection(_paths.salesCollection())
        .where('status', isEqualTo: 'voided')
        .get();
    var restored = false;
    for (final doc in snapshot.docs) {
      restored = await _applyLocalVoidFromRemote(doc.id) || restored;
    }
    return restored;
  }

  Future<bool> _applyLocalVoidFromRemote(String saleId) async {
    final sale = await _saleDao.findById(saleId);
    if (sale == null || sale.status != 'completed') {
      return false;
    }

    final items = await _saleDao.getItemsForSale(saleId);
    final now = DateTime.now();
    await _saleDao.voidSale(
      saleId: saleId,
      outboxEntry: SyncOutboxCompanion.insert(
        id: 'remote-void-$saleId',
        entityType: 'sale_void',
        entityId: saleId,
        payload: jsonEncode({
          'saleId': saleId,
          'voidedAt': now.toIso8601String(),
          'source': 'remote',
        }),
        createdAt: now,
      ),
    );

    await _restoreCouponAfterVoid(sale);
    await _voidReceiptCouponAfterVoid(sale);

    final customerId = sale.customerId;
    if (customerId != null && customerId.isNotEmpty) {
      final delta = sale.pointsRedeemed - sale.pointsEarned;
      if (delta != 0) {
        final customer = await _customerDao.findById(customerId);
        if (customer != null) {
          final nextBalance = (customer.pointsBalance + delta).clamp(
            0,
            1 << 30,
          );
          await _customerDao.updatePointsBalance(customerId, nextBalance);
          await _syncOutboxDao.enqueueUpsert(
            id: 'remote-void-points-$saleId',
            entityType: 'customer_points',
            entityId: customerId,
            payload: jsonEncode({
              'customerId': customerId,
              'delta': delta,
              'saleId': saleId,
              'reason': 'sale_void',
            }),
          );
        }
      }
    }

    for (final item in items) {
      final productId = item.productId;
      if (productId == null || productId.isEmpty) {
        continue;
      }
      await _syncOutboxDao.enqueueUpsert(
        id: 'remote-void-stock-$saleId-$productId',
        entityType: 'product_stock',
        entityId: productId,
        payload: jsonEncode({'productId': productId}),
      );
    }

    final originalMovements = await _saleDao.getSaleStockMovements(saleId);
    for (final movement in originalMovements) {
      final batchId = movement.batchId;
      if (batchId != null) {
        await _syncOutboxDao.enqueueUpsert(
          id: 'remote-void-batch-$saleId-$batchId',
          entityType: 'product_batch',
          entityId: batchId,
          payload: jsonEncode({'batchId': batchId}),
        );
        continue;
      }
      final locationId = movement.locationId;
      if (locationId == null) {
        continue;
      }
      final stockRow = await _productStockByLocationDao
          .findByProductAndLocation(
            productId: movement.productId,
            locationId: locationId,
          );
      if (stockRow == null) {
        continue;
      }
      await _syncOutboxDao.enqueueUpsert(
        id: 'remote-void-loc-$saleId-${stockRow.id}',
        entityType: 'product_stock_by_location',
        entityId: stockRow.id,
        payload: jsonEncode({'rowId': stockRow.id}),
      );
    }
    return true;
  }

  Future<void> _voidReceiptCouponAfterVoid(Sale sale) async {
    final code = sale.receiptCouponCode;
    if (code == null || code.isEmpty) return;
    await _couponDao.voidUnused(code: code, voidedAt: DateTime.now());
    await _syncOutboxDao.enqueueUpsert(
      id: 'remote-void-receipt-coupon-$code-${sale.id}',
      entityType: 'coupon',
      entityId: code,
      payload: jsonEncode({'code': code}),
    );
  }

  Future<void> _restoreCouponAfterVoid(Sale sale) async {
    final code = sale.couponCode;
    if (code == null || code.isEmpty) return;
    if (await _couponDao.hasRestoreForSale(sale.id)) return;
    final campaign = sale.couponCampaignId == null
        ? null
        : await _couponDao.findCampaign(sale.couponCampaignId!);
    final unique = campaign?.codeMode == 'unique';
    final now = DateTime.now();
    await _couponDao.restoreUse(code: code, restoredAt: now, unique: unique);
    final redemptionId = 'restore-${sale.id}';
    await _couponDao.insertRedemption(
      CouponRedemptionsCompanion.insert(
        id: redemptionId,
        campaignId: sale.couponCampaignId ?? '',
        code: code,
        customerId: sale.customerId ?? '',
        saleId: sale.id,
        discountSatang: (sale.couponDiscount * 100).round(),
        kind: 'restore',
        createdAt: now,
      ),
    );
    await _syncOutboxDao.enqueueUpsert(
      id: 'remote-void-coupon-$code-${sale.id}',
      entityType: 'coupon',
      entityId: code,
      payload: jsonEncode({'code': code}),
    );
    await _syncOutboxDao.enqueueUpsert(
      id: 'remote-void-coupon-redemption-${sale.id}',
      entityType: 'coupon_redemption',
      entityId: redemptionId,
      payload: jsonEncode({'id': redemptionId}),
    );
  }

  Future<void> _applyRemoteMoneyServiceStatuses({
    List<String>? entityTypes,
  }) async {
    final types = entityTypes?.toSet();
    if (types != null && !types.contains('money_service_order')) {
      return;
    }
    final snapshot = await _firestore
        .collection(_paths.moneyServiceOrdersCollection())
        .where('status', whereIn: const ['settled', 'voided'])
        .get();
    for (final doc in snapshot.docs) {
      final remoteStatus = doc.data()['status'] as String?;
      if (remoteStatus != 'settled' && remoteStatus != 'voided') {
        continue;
      }
      final local = await _moneyServiceDao.findOrderById(doc.id);
      if (local == null || local.status == remoteStatus) {
        continue;
      }
      if (local.status == 'voided') {
        continue;
      }
      await _moneyServiceDao.applyRemoteStatus(doc.id, remoteStatus!);
    }
  }

  Future<void> _pushCustomer(String customerId) async {
    final local = await _customerDao.findById(customerId);
    if (local == null) return;

    final ref = _firestore.doc(_paths.customerDoc(customerId));
    final counterRef = _firestore.doc(_paths.customersCounterDoc());
    final needsCode = local.code.isEmpty || local.code.startsWith('TMP-');

    await _firestore.runTransaction((tx) async {
      // Firestore requires every read before the first write.
      final existing = await tx.get(ref);
      var code = local.code;
      if (needsCode) {
        final counter = await tx.get(counterRef);
        final lastNumber =
            (counter.data()?['lastNumber'] as num?)?.toInt() ?? 0;
        final next = lastNumber + 1;
        code = 'CU${next.toString().padLeft(6, '0')}';
        tx.set(counterRef, {'lastNumber': next, 'lastCustomerId': customerId});
      }
      final payload = <String, dynamic>{
        'code': code,
        'name': local.name,
        'phone': local.phone,
        'email': local.email,
        'note': local.note,
        'isActive': local.isActive,
        'customerGroup': local.customerGroup,
        'createdAt': Timestamp.fromDate(local.createdAt),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      // Existing members change points only through customer_points.
      if (!existing.exists) {
        payload['pointsBalance'] = local.pointsBalance;
      }
      tx.set(ref, payload, SetOptions(merge: true));
    });

    final remote = await ref.get();
    final code = remote.data()?['code'] as String? ?? local.code;
    await _customerDao.upsert(
      CustomersCompanion(
        id: Value(local.id),
        code: Value(code),
        name: Value(local.name),
        phone: Value(local.phone),
        email: Value(local.email),
        note: Value(local.note),
        isActive: Value(local.isActive),
        pointsBalance: Value(local.pointsBalance),
        customerGroup: Value(local.customerGroup),
        createdAt: Value(local.createdAt),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('synced'),
      ),
    );
  }

  Future<void> _pushCustomerPoints(SyncOutboxData entry) async {
    final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    final delta = (payload['delta'] as num?)?.toInt() ?? 0;
    final applyDelta = payload['applyDelta'] as bool? ?? true;
    if (delta == 0) return;

    final ref = _firestore.doc(_paths.customerDoc(entry.entityId));
    final ledgerRef = _firestore.doc(_paths.customerPointLedgerDoc(entry.id));
    var customerCode = '';
    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) {
        throw StateError('ยังไม่พบสมาชิกบนคลาวด์');
      }
      final ledgerSnap = await tx.get(ledgerRef);
      customerCode = snap.data()?['code'] as String? ?? '';
      final current = (snap.data()?['pointsBalance'] as num?)?.toInt() ?? 0;
      if (ledgerSnap.exists) {
        return;
      }
      final next = applyDelta ? (current + delta).clamp(0, 1 << 30) : current;
      if (applyDelta) {
        tx.update(ref, {
          'pointsBalance': next,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      tx.set(ledgerRef, {
        'customerId': entry.entityId,
        'customerCode': customerCode,
        'delta': delta,
        'balanceAfter': next,
        'reason':
            payload['reason'] as String? ??
            (delta >= 0 ? 'sale_earn' : 'sale_redeem'),
        'saleId': payload['saleId'] as String?,
        'source': 'tablet',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    final local = await _customerDao.findById(entry.entityId);
    if (local != null) {
      final profilePending = await _syncOutboxDao.hasEntry(
        entityType: 'customer',
        entityId: entry.entityId,
      );
      await _customerDao.upsert(
        CustomersCompanion(
          id: Value(local.id),
          code: Value(local.code),
          name: Value(local.name),
          phone: Value(local.phone),
          email: Value(local.email),
          note: Value(local.note),
          isActive: Value(local.isActive),
          pointsBalance: Value(local.pointsBalance),
          customerGroup: Value(local.customerGroup),
          createdAt: Value(local.createdAt),
          updatedAt: Value(local.updatedAt),
          syncStatus: Value(profilePending ? 'pending' : 'synced'),
        ),
      );
    }
  }

  Future<void> _pushLoyaltySettings() async {
    final local = await _customerDao.getLoyaltySettings();
    if (local == null) return;
    await _firestore.doc(_paths.loyaltySettingsDoc()).set({
      'earnEnabled': local.earnEnabled,
      'earnBahtPerPoint': local.earnBahtPerPoint,
      'redeemEnabled': local.redeemEnabled,
      'redeemBahtPerPoint': local.redeemBahtPerPoint,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _customerDao.upsertLoyaltySettings(
      LoyaltySettingsCompanion(
        id: const Value(CustomerDao.loyaltySettingsRowId),
        earnEnabled: Value(local.earnEnabled),
        earnBahtPerPoint: Value(local.earnBahtPerPoint),
        redeemEnabled: Value(local.redeemEnabled),
        redeemBahtPerPoint: Value(local.redeemBahtPerPoint),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('synced'),
      ),
    );
  }

  Future<void> _pullCustomers() async {
    final snapshot = await _firestore
        .collection(_paths.customersCollection())
        .get();
    await _applyRemoteCustomers(snapshot.docs);
  }

  Future<void> _applyRemoteCustomers(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    for (final doc in docs) {
      final data = doc.data();
      final remoteUpdatedAt = _readDateTime(data['updatedAt']);
      final local = await _customerDao.findById(doc.id);
      if (local != null && local.syncStatus == 'pending') continue;
      if (local != null && !local.updatedAt.isBefore(remoteUpdatedAt)) {
        continue;
      }
      await _customerDao.upsert(
        CustomersCompanion.insert(
          id: doc.id,
          code: data['code'] as String? ?? doc.id,
          name: data['name'] as String? ?? 'ไม่ระบุ',
          phone: data['phone'] as String? ?? '',
          email: Value(data['email'] as String?),
          note: Value(data['note'] as String? ?? ''),
          isActive: Value(data['isActive'] as bool? ?? true),
          pointsBalance: Value((data['pointsBalance'] as num?)?.toInt() ?? 0),
          customerGroup: Value(_parseCustomerGroup(data['customerGroup'])),
          createdAt: _readDateTime(data['createdAt']),
          updatedAt: remoteUpdatedAt,
          syncStatus: const Value('synced'),
        ),
      );
    }
  }

  Future<void> _pullPromotions() async {
    final snapshot = await _firestore
        .collection(_paths.promotionsCollection())
        .get();
    final remoteIds = <String>{};
    for (final doc in snapshot.docs) {
      remoteIds.add(doc.id);
      final data = doc.data();
      await _promotionDao.upsert(
        PromotionsCompanion.insert(
          id: doc.id,
          name: data['name'] as String? ?? 'ไม่ระบุ',
          isActive: Value(data['isActive'] as bool? ?? true),
          startsAt: Value(_readNullableDateTime(data['startsAt'])),
          endsAt: Value(_readNullableDateTime(data['endsAt'])),
          kind: data['kind'] as String? ?? 'group_price',
          customerGroup: Value(data['customerGroup'] as String?),
          productId: Value(data['productId'] as String?),
          categoryId: Value(data['categoryId'] as String?),
          discountType: data['discountType'] as String? ?? 'amount',
          amountSatang: Value((data['amountSatang'] as num?)?.toInt()),
          percent: Value((data['percent'] as num?)?.toInt()),
          specialPriceSatang: Value(
            (data['specialPriceSatang'] as num?)?.toInt(),
          ),
          minSpendSatang: Value((data['minSpendSatang'] as num?)?.toInt()),
          updatedAt: _readDateTime(data['updatedAt']),
        ),
      );
    }
    await _promotionDao.deleteMissing(remoteIds);
  }

  Future<void> _pullCoupons() async {
    final campaignSnapshot = await _firestore
        .collection(_paths.couponCampaignsCollection())
        .get();
    final campaignIds = <String>{};
    for (final doc in campaignSnapshot.docs) {
      campaignIds.add(doc.id);
      final data = doc.data();
      await _couponDao.upsertCampaign(
        CouponCampaignsCompanion.insert(
          id: doc.id,
          name: data['name'] as String? ?? 'ไม่ระบุ',
          isActive: Value(data['isActive'] as bool? ?? true),
          startsAt: Value(_readNullableDateTime(data['startsAt'])),
          endsAt: Value(_readNullableDateTime(data['endsAt'])),
          codeMode: data['codeMode'] as String? ?? 'shared',
          sharedCode: Value(data['sharedCode'] as String?),
          audience: data['audience'] as String? ?? 'all',
          customerGroup: Value(data['customerGroup'] as String?),
          assignedCustomerId: Value(data['assignedCustomerId'] as String?),
          scope: data['scope'] as String? ?? 'bill',
          productId: Value(data['productId'] as String?),
          categoryId: Value(data['categoryId'] as String?),
          discountType: data['discountType'] as String? ?? 'amount',
          amountSatang: Value((data['amountSatang'] as num?)?.toInt()),
          percent: Value((data['percent'] as num?)?.toInt()),
          maxDiscountSatang: Value(
            (data['maxDiscountSatang'] as num?)?.toInt(),
          ),
          minSpendSatang: Value((data['minSpendSatang'] as num?)?.toInt()),
          maxUses: Value((data['maxUses'] as num?)?.toInt()),
          maxUsesPerCustomer: Value(
            (data['maxUsesPerCustomer'] as num?)?.toInt(),
          ),
          updatedAt: _readDateTime(data['updatedAt']),
        ),
      );
    }
    await _couponDao.deleteMissingCampaigns(campaignIds);

    final couponSnapshot = await _firestore
        .collection(_paths.couponsCollection())
        .get();
    final remoteCodes = <String>{};
    for (final doc in couponSnapshot.docs) {
      remoteCodes.add(doc.id);
      final local = await _couponDao.findCoupon(doc.id);
      if (local != null && local.syncStatus == 'pending') {
        continue;
      }
      final data = doc.data();
      await _couponDao.upsertCoupon(
        CouponsCompanion.insert(
          code: doc.id,
          campaignId: data['campaignId'] as String? ?? '',
          status: Value(data['status'] as String? ?? 'unused'),
          assignedCustomerId: Value(data['assignedCustomerId'] as String?),
          usedSaleId: Value(data['usedSaleId'] as String?),
          usedAt: Value(_readNullableDateTime(data['usedAt'])),
          usedCount: Value((data['usedCount'] as num?)?.toInt() ?? 0),
          updatedAt: _readDateTime(data['updatedAt']),
          syncStatus: const Value('synced'),
        ),
      );
    }
    await _couponDao.deleteMissingCoupons(remoteCodes);

    final redemptionSnapshot = await _firestore
        .collection(_paths.couponRedemptionsCollection())
        .get();
    for (final doc in redemptionSnapshot.docs) {
      final existing = await _couponDao.findRedemption(doc.id);
      if (existing != null) continue;
      final data = doc.data();
      await _couponDao.insertRedemption(
        CouponRedemptionsCompanion.insert(
          id: doc.id,
          campaignId: data['campaignId'] as String? ?? '',
          code: data['code'] as String? ?? '',
          customerId: data['customerId'] as String? ?? '',
          saleId: data['saleId'] as String? ?? '',
          discountSatang: (data['discountSatang'] as num?)?.toInt() ?? 0,
          kind: data['kind'] as String? ?? 'redeem',
          createdAt: _readDateTime(data['createdAt']),
          syncStatus: const Value('synced'),
        ),
      );
    }
  }

  static const _uniqueAlphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
  static const _uniqueIssueMax = 200;

  String _generateUniqueCouponCode() {
    final rng = Random();
    final buffer = StringBuffer();
    for (var i = 0; i < 8; i += 1) {
      buffer.write(_uniqueAlphabet[rng.nextInt(_uniqueAlphabet.length)]);
    }
    return buffer.toString();
  }

  @override
  Future<List<String>> issueUniqueCoupons({
    required String campaignId,
    required int count,
  }) async {
    if (count < 1 || count > _uniqueIssueMax) {
      throw Exception('จำนวนคูปองย่อยต้องอยู่ระหว่าง 1 ถึง $_uniqueIssueMax');
    }
    if (!await _hasConnectivity()) {
      throw Exception('ต้องเชื่อมต่ออินเทอร์เน็ตเพื่อออกคูปองย่อย');
    }
    final campaign = await _couponDao.findCampaign(campaignId);
    if (campaign == null) {
      throw Exception('ไม่พบแคมเปญคูปอง');
    }
    if (campaign.codeMode != 'unique') {
      throw Exception('ออกคูปองย่อยได้เฉพาะแคมเปญรหัสไม่ซ้ำ');
    }

    final codes = <String>[];
    var attempts = 0;
    while (codes.length < count && attempts < count * 20) {
      attempts += 1;
      final code = _generateUniqueCouponCode();
      if (codes.contains(code)) continue;
      if (await _couponDao.findCoupon(code) != null) continue;
      final existing = await _firestore.doc(_paths.couponDoc(code)).get();
      if (existing.exists) continue;
      codes.add(code);
    }
    if (codes.length < count) {
      throw Exception('สร้างรหัสไม่ซ้ำไม่สำเร็จ กรุณาลองใหม่');
    }

    final assignedCustomerId = campaign.audience == 'member'
        ? campaign.assignedCustomerId
        : null;
    final now = DateTime.now();
    for (final code in codes) {
      await _firestore.doc(_paths.couponDoc(code)).set({
        'campaignId': campaignId,
        'code': code,
        'status': 'unused',
        'assignedCustomerId': assignedCustomerId,
        'usedSaleId': null,
        'usedAt': null,
        'usedCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await _couponDao.upsertCoupon(
        CouponsCompanion.insert(
          code: code,
          campaignId: campaignId,
          status: const Value('unused'),
          assignedCustomerId: Value(assignedCustomerId),
          usedCount: const Value(0),
          updatedAt: now,
          syncStatus: const Value('synced'),
        ),
      );
    }
    await _firestore.doc(_paths.couponCampaignDoc(campaignId)).update({
      'uniqueCount': FieldValue.increment(count),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return codes;
  }

  Future<void> _pushCoupon(String code) async {
    final coupon = await _couponDao.findCoupon(code);
    if (coupon == null) return;
    await _firestore.doc(_paths.couponDoc(code)).set({
      'campaignId': coupon.campaignId,
      'code': coupon.code,
      'status': coupon.status,
      'assignedCustomerId': coupon.assignedCustomerId,
      'usedSaleId': coupon.usedSaleId,
      'usedAt': coupon.usedAt == null
          ? null
          : Timestamp.fromDate(coupon.usedAt!),
      'usedCount': coupon.usedCount,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _couponDao.markCouponSynced(code);
  }

  Future<void> _pushCouponRedemption(String id) async {
    final row = await _couponDao.findRedemption(id);
    if (row == null) return;
    await _firestore.doc(_paths.couponRedemptionDoc(id)).set({
      'campaignId': row.campaignId,
      'code': row.code,
      'customerId': row.customerId,
      'saleId': row.saleId,
      'discountSatang': row.discountSatang,
      'kind': row.kind,
      'createdAt': Timestamp.fromDate(row.createdAt),
    });
    await _couponDao.markRedemptionSynced(id);
  }

  Future<void> _syncLiveListenersForUser(User? user) async {
    await _stopLiveListeners();
    if (user == null || user.isAnonymous) return;

    void listen(String path, String kind) {
      _settingsSubs.add(
        _firestore.doc(path).snapshots().listen((_) {
          unawaited(_applyRemoteSettings(kind));
        }, onError: (_) {}),
      );
    }

    listen(_paths.loyaltySettingsDoc(), 'loyalty');
    listen(_paths.manualDiscountSettingsDoc(), 'manual_discount');
    listen(_paths.receiptSettingsDoc(), 'receipt');
    listen(_paths.moneyServiceSettingsDoc(), 'money_services');
    listen(_paths.receiptCouponSettingsDoc(), 'receipt_coupon');
    listen(_paths.shelfLabelSettingsDoc(), 'shelf_label');
    unawaited(() async {
      try {
        await _laundryCloudService.pullAll();
      } on Object {
        // Cards stay on the last local cache until the next sync.
      }
    }());

    _customersSub = _firestore
        .collection(_paths.customersCollection())
        .snapshots()
        .listen((snapshot) {
          unawaited(_applyLiveCustomers(snapshot.docs));
        }, onError: (_) {});

    void listenCoupons(String collectionPath) {
      _couponSubs.add(
        _firestore.collection(collectionPath).snapshots().listen((_) {
          unawaited(_applyLiveCoupons());
        }, onError: (_) {}),
      );
    }

    listenCoupons(_paths.couponCampaignsCollection());
    listenCoupons(_paths.couponsCollection());
    listenCoupons(_paths.couponRedemptionsCollection());

    _voidedSalesSub = _firestore
        .collection(_paths.salesCollection())
        .where('status', isEqualTo: 'voided')
        .snapshots()
        .listen((_) {
          unawaited(_applyLiveSaleVoids());
        }, onError: (_) {});
  }

  Future<void> _applyLiveSaleVoids() async {
    try {
      final restored = await _applyRemoteSaleVoids();
      if (restored) {
        await pushPending(_saleRestoreEntityTypes);
      }
    } on Object {
      _restorePushQueued = true;
      if (!_isFlushing) {
        unawaited(pushPending(_saleRestoreEntityTypes));
      }
    }
  }

  Future<void> _stopLiveListeners() async {
    final subs = List.of(_settingsSubs);
    _settingsSubs.clear();
    for (final sub in subs) {
      await sub.cancel();
    }
    await _customersSub?.cancel();
    _customersSub = null;
    await _voidedSalesSub?.cancel();
    _voidedSalesSub = null;
    final couponSubs = List.of(_couponSubs);
    _couponSubs.clear();
    for (final sub in couponSubs) {
      await sub.cancel();
    }
  }

  Future<void> _applyLiveCoupons() async {
    _couponsPullQueued = true;
    if (_couponsApplyRunning) return;
    _couponsApplyRunning = true;
    try {
      while (_couponsPullQueued) {
        _couponsPullQueued = false;
        await _pullCoupons();
        if (!_couponsChangedController.isClosed) {
          _couponsChangedController.add(null);
        }
      }
    } on Object {
      // Keep selling; the next snapshot or manual sync retries.
    } finally {
      _couponsApplyRunning = false;
    }
    if (_couponsPullQueued) {
      unawaited(_applyLiveCoupons());
    }
  }

  Future<void> _applyLiveCustomers(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    _pendingCustomerDocs = docs;
    _customersPullQueued = true;
    if (_customersApplyRunning) return;
    _customersApplyRunning = true;
    try {
      while (_customersPullQueued) {
        _customersPullQueued = false;
        final pending = _pendingCustomerDocs;
        if (pending == null) break;
        await _applyRemoteCustomers(pending);
        if (!_customersChangedController.isClosed) {
          _customersChangedController.add(null);
        }
      }
    } on Object {
      // Keep selling; the next snapshot or manual sync retries.
    } finally {
      _customersApplyRunning = false;
    }
    if (_customersPullQueued && _pendingCustomerDocs != null) {
      unawaited(_applyLiveCustomers(_pendingCustomerDocs!));
    }
  }

  Future<void> _applyRemoteSettings(String kind) async {
    _pendingSettingsPulls.add(kind);
    if (_settingsApplyRunning) return;
    _settingsApplyRunning = true;
    try {
      while (_pendingSettingsPulls.isNotEmpty) {
        final kinds = _pendingSettingsPulls.toList(growable: false);
        _pendingSettingsPulls.clear();
        for (final item in kinds) {
          switch (item) {
            case 'loyalty':
              await _pullLoyaltySettings();
            case 'manual_discount':
              await _pullManualDiscountSettings();
            case 'receipt':
              await _pullReceiptSettings();
            case 'money_services':
              await _pullMoneyServiceSettings();
            case 'receipt_coupon':
              await _pullReceiptCouponSettings();
            case 'shelf_label':
              await _pullShelfLabelSettings();
          }
        }
        if (!_settingsChangedController.isClosed) {
          _settingsChangedController.add(null);
        }
      }
    } on Object {
      // Keep selling; the next snapshot or manual sync retries.
    } finally {
      _settingsApplyRunning = false;
    }
  }

  Future<void> _pullLoyaltySettings() async {
    final snap = await _firestore.doc(_paths.loyaltySettingsDoc()).get();
    if (!snap.exists) return;
    final data = snap.data()!;
    final local = await _customerDao.getLoyaltySettings();
    if (local != null && local.syncStatus == 'pending') return;
    final remoteUpdatedAt = _readNullableDateTime(data['updatedAt']);
    if (local?.updatedAt != null &&
        remoteUpdatedAt != null &&
        !local!.updatedAt!.isBefore(remoteUpdatedAt)) {
      return;
    }
    await _customerDao.upsertLoyaltySettings(
      LoyaltySettingsCompanion.insert(
        id: CustomerDao.loyaltySettingsRowId,
        earnEnabled: Value(data['earnEnabled'] as bool? ?? true),
        earnBahtPerPoint: Value(
          (data['earnBahtPerPoint'] as num?)?.toInt() ?? 25,
        ),
        redeemEnabled: Value(data['redeemEnabled'] as bool? ?? true),
        redeemBahtPerPoint: Value(
          (data['redeemBahtPerPoint'] as num?)?.toInt() ?? 1,
        ),
        updatedAt: Value(remoteUpdatedAt),
        syncStatus: const Value('synced'),
      ),
    );
  }

  Future<void> _pullShelfLabelSettings() async {
    final snap = await _firestore.doc(_paths.shelfLabelSettingsDoc()).get();
    final data = snap.data();
    if (data == null) return;
    // Web is the only writer — always overwrite the local cache.
    await _shelfLabelRepository.applyRemote(ShelfLabelSettings.fromJson(data));
  }

  Future<void> _pullReceiptCouponSettings() async {
    final snap = await _firestore.doc(_paths.receiptCouponSettingsDoc()).get();
    final data = snap.data();
    if (data == null) return;
    // Web is the only writer — always overwrite the local cache.
    await _couponDao.upsertReceiptCouponSettings(
      ReceiptCouponSettingsCompanion.insert(
        id: CouponDao.receiptCouponSettingsRowId,
        enabled: Value(data['enabled'] as bool? ?? false),
        campaignId: Value(data['campaignId'] as String?),
        minSpend: Value((data['minSpend'] as num?)?.toDouble() ?? 300),
        audience: Value(data['audience'] as String? ?? 'members'),
        headerText: Value(data['headerText'] as String? ?? ''),
        updatedAt: Value(_readNullableDateTime(data['updatedAt'])),
      ),
    );
  }

  Future<void> _pullManualDiscountSettings() async {
    final snap = await _firestore.doc(_paths.manualDiscountSettingsDoc()).get();
    if (!snap.exists) return;
    final data = snap.data()!;
    final local = await _manualDiscountSettingsDao.getSettings();
    if (local != null && local.syncStatus == 'pending') return;
    final remoteUpdatedAt = _readNullableDateTime(data['updatedAt']);
    if (local?.updatedAt != null &&
        remoteUpdatedAt != null &&
        !local!.updatedAt!.isBefore(remoteUpdatedAt)) {
      return;
    }
    await _manualDiscountSettingsDao.upsertSettings(
      ManualDiscountSettingsCompanion.insert(
        id: ManualDiscountSettingsDao.settingsRowId,
        enabled: Value(data['enabled'] as bool? ?? true),
        requireReason: Value(data['requireReason'] as bool? ?? true),
        cashierMaxLine: Value(
          (data['cashierMaxLine'] as num?)?.toDouble() ?? 20,
        ),
        cashierMaxBill: Value(
          (data['cashierMaxBill'] as num?)?.toDouble() ?? 50,
        ),
        cashierMaxTotal: Value(
          (data['cashierMaxTotal'] as num?)?.toDouble() ?? 50,
        ),
        updatedAt: Value(remoteUpdatedAt),
        syncStatus: const Value('synced'),
      ),
    );
  }

  Future<void> _pushManualDiscountSettings() async {
    final local = await _manualDiscountSettingsDao.getSettings();
    if (local == null) return;
    await _firestore.doc(_paths.manualDiscountSettingsDoc()).set({
      'enabled': local.enabled,
      'requireReason': local.requireReason,
      'cashierMaxLine': local.cashierMaxLine,
      'cashierMaxBill': local.cashierMaxBill,
      'cashierMaxTotal': local.cashierMaxTotal,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _manualDiscountSettingsDao.upsertSettings(
      ManualDiscountSettingsCompanion(
        id: const Value(ManualDiscountSettingsDao.settingsRowId),
        enabled: Value(local.enabled),
        requireReason: Value(local.requireReason),
        cashierMaxLine: Value(local.cashierMaxLine),
        cashierMaxBill: Value(local.cashierMaxBill),
        cashierMaxTotal: Value(local.cashierMaxTotal),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('synced'),
      ),
    );
  }

  Future<void> _pullMoneyServiceSettings() async {
    final snap = await _firestore.doc(_paths.moneyServiceSettingsDoc()).get();
    if (!snap.exists) return;
    final data = snap.data()!;
    // Web is source of truth for fee/enabled — always overwrite local cache.
    final remoteUpdatedAt = _readNullableDateTime(data['updatedAt']);
    final payload = jsonEncode({
      'services': data['services'] ?? <Object?>[],
      'carriers': data['carriers'] ?? <Object?>[],
    });
    await _moneyServiceDao.upsertSettings(
      MoneyServiceSettingsCompanion.insert(
        id: MoneyServiceDao.settingsRowId,
        payloadJson: payload,
        updatedAt: Value(remoteUpdatedAt ?? DateTime.now()),
        syncStatus: const Value('synced'),
      ),
    );
  }

  Future<void> _pushMoneyServiceOrder(String orderId) async {
    final order = await _moneyServiceDao.findOrderById(orderId);
    if (order == null) return;

    final orderRef = _firestore.doc(_paths.moneyServiceOrderDoc(orderId));
    final remote = await orderRef.get();
    final remoteStatus = remote.data()?['status'] as String?;
    if ((remoteStatus == 'settled' || remoteStatus == 'voided') &&
        order.status == 'confirmed') {
      await _moneyServiceDao.applyRemoteStatus(orderId, remoteStatus!);
      return;
    }

    final counterRef = _firestore.doc(_paths.moneyServiceOrdersCounterDoc());

    await _firestore.runTransaction((tx) async {
      final counterSnap = await tx.get(counterRef);
      final lastNumber =
          (counterSnap.data()?['lastNumber'] as num?)?.toInt() ?? 0;
      final seq = order.orderSeq;
      final nextCounter = seq > lastNumber ? seq : lastNumber;
      tx
        ..set(counterRef, {'lastNumber': nextCounter, 'lastOrderId': orderId})
        ..set(orderRef, {
          'orderNo': order.orderNo,
          'orderSeq': seq,
          'type': order.type,
          'principalSatang': order.principalSatang,
          'feeSatang': order.feeSatang,
          'feeDiscountSatang': order.feeDiscountSatang,
          'totalSatang': order.totalSatang,
          'totalAmount': order.totalSatang / 100,
          'paymentMethod': order.paymentMethod,
          'phone': order.phone,
          'carrierId': order.carrierId,
          'carrierName': order.carrierName,
          'bankName': order.bankName,
          'bankAccountNumber': order.bankAccountNumber,
          'note': order.note,
          'status': order.status,
          'cashierUid': order.cashierUid,
          'cashierName': order.cashierName,
          'source': 'tablet',
          'createdAt': Timestamp.fromDate(order.createdAt),
          'updatedAt': FieldValue.serverTimestamp(),
        });
    });

    // ยกเลิกใบบริการเงิน → ลบ JV money_service_{id} ถ้าเคยดึงเข้าสมุดรายวัน
    if (order.status == 'voided') {
      await _firestore
          .doc(_paths.journalEntryDoc('money_service', orderId))
          .delete();
      await _firestore
          .doc(_paths.journalEntryDoc('money_service_settle', orderId))
          .delete();
    }

    await _moneyServiceDao.markOrderSynced(orderId);
  }

  Future<void> _pullReceiptSettings() async {
    final snap = await _firestore.doc(_paths.receiptSettingsDoc()).get();
    final data = snap.data();
    if (data == null) return;
    // Web is the single writer for receipt profiles — always apply remote.
    final remoteUpdatedAt =
        _readNullableDateTime(data['updatedAt']) ?? DateTime.now().toUtc();
    final profileName = data['activeProfileName'] as String?;

    final saleRaw = data['sale'];
    final Map<String, dynamic> saleMap;
    if (saleRaw is Map) {
      saleMap = Map<String, dynamic>.from(saleRaw);
    } else {
      saleMap = Map<String, dynamic>.from(data)
        ..remove('sale')
        ..remove('moneyService')
        ..remove('transfer')
        ..remove('activeProfileId')
        ..remove('activeProfileName')
        ..remove('updatedAt');
    }

    await _printProfileRepository.applyRemoteReceiptLayout(
      layout: ReceiptLayout.fromJson(saleMap),
      updatedAt: remoteUpdatedAt,
      profileName: profileName,
    );

    final moneyRaw = data['moneyService'];
    if (moneyRaw is Map) {
      await _printProfileRepository.applyRemoteMoneyServiceReceiptLayout(
        layout: ReceiptLayout.fromJson(Map<String, dynamic>.from(moneyRaw)),
        updatedAt: remoteUpdatedAt,
        profileName: profileName,
      );
    }

    final transferRaw = data['transfer'] ?? data['moneyService'];
    if (transferRaw is Map) {
      await _printProfileRepository.applyRemoteTransferReceiptLayout(
        layout: ReceiptLayout.fromJson(Map<String, dynamic>.from(transferRaw)),
        updatedAt: remoteUpdatedAt,
        profileName: profileName,
      );
    }
  }

  Future<void> _pullCategories() async {
    final snapshot = await _firestore
        .collection(_paths.categoriesCollection())
        .get();
    final total = snapshot.docs.length;
    var processed = 0;
    _reportProgress('categories', 0, total);

    for (final doc in snapshot.docs) {
      processed++;
      _reportProgress('categories', processed, total);
      final data = doc.data();
      final remoteUpdatedAt = _readDateTime(data['updatedAt']);
      final local = await _categoryDao.findById(doc.id);
      if (local != null && !local.updatedAt.isBefore(remoteUpdatedAt)) {
        continue;
      }

      final name = data['name'] as String? ?? 'ไม่ระบุ';
      await _syncEntityDao.upsertCategoryFromRemote(
        CategoriesCompanion.insert(
          id: doc.id,
          name: name,
          sortOrder: Value((data['sortOrder'] as num?)?.toInt() ?? 0),
          createdAt: _readDateTime(data['createdAt']),
          updatedAt: remoteUpdatedAt,
        ),
      );
      _addHistoryItem(
        entityType: 'category',
        entityId: doc.id,
        title: name,
        direction: 'pull',
      );
    }
  }

  Future<void> _pullProducts() async {
    const pageSize = 300;
    final localProducts = await _syncEntityDao.getProductsEligibleForPull();
    final localById = {for (final row in localProducts) row.id: row};
    var totalProducts = 0;
    try {
      final countSnap = await _firestore
          .collection(_paths.productsCollection())
          .count()
          .get();
      totalProducts = countSnap.count ?? 0;
    } on Object {
      totalProducts = 0;
    }
    var processedProducts = 0;
    _reportProgress('products', 0, totalProducts);

    Query<Map<String, dynamic>> query = _firestore
        .collection(_paths.productsCollection())
        .orderBy(FieldPath.documentId)
        .limit(pageSize);

    final remoteProductIds = <String>{};

    while (true) {
      final snapshot = await query.get();
      if (snapshot.docs.isEmpty) {
        break;
      }

      for (final doc in snapshot.docs) {
        remoteProductIds.add(doc.id);
        processedProducts++;
        _reportProgress('products', processedProducts, totalProducts);
        final data = doc.data();
        final local = localById[doc.id];
        if (local != null && local.syncStatus == 'pending') {
          continue;
        }

        final remoteUpdatedAt = _readDateTime(data['updatedAt']);
        final remoteImageUpdatedAt = _readNullableDateTime(
          data['imageUpdatedAt'],
        );
        final remoteImageUrl = data['imageUrl'] as String?;
        final remoteEarnsPoints = data['earnsPoints'] as bool? ?? true;
        final productBodyChanged =
            local == null ||
            _epochSecond(local.updatedAt) < _epochSecond(remoteUpdatedAt) ||
            (local.syncStatus == 'synced' &&
                _epochSecond(local.updatedAt) >
                    _epochSecond(remoteUpdatedAt)) ||
            local.earnsPoints != remoteEarnsPoints;
        final imageChanged = _remoteImageChanged(
          local: local,
          remoteImageUrl: remoteImageUrl,
          remoteImageUpdatedAt: remoteImageUpdatedAt,
        );

        if (!productBodyChanged && !imageChanged) {
          continue;
        }

        if (productBodyChanged) {
          final name = data['name'] as String? ?? 'ไม่ระบุ';
          final price = (data['price'] as num?)?.toDouble() ?? 0;
          final stock = (data['stock'] as num?)?.toInt() ?? 0;
          if (imageChanged) {
            await _deleteLocalProductImage(local?.imageLocalPath);
          }
          await _syncEntityDao.upsertProductFromRemote(
            ProductsCompanion.insert(
              id: doc.id,
              barcode: Value(data['barcode'] as String?),
              sku: Value(data['sku'] as String?),
              name: name,
              categoryId: Value(data['categoryId'] as String?),
              unit: Value(data['unit'] as String? ?? 'ชิ้น'),
              price: price,
              cost: Value((data['cost'] as num?)?.toDouble()),
              stock: Value(stock),
              isActive: Value(data['isActive'] as bool? ?? true),
              isQuickKey: Value(data['isQuickKey'] as bool? ?? false),
              isVatable: Value(data['isVatable'] as bool? ?? true),
              earnsPoints: Value(remoteEarnsPoints),
              tracksExpiry: Value(data['tracksExpiry'] as bool? ?? false),
              expiryAlertDays: Value(
                (data['expiryAlertDays'] as num?)?.toInt(),
              ),
              defaultShelfLifeDays: Value(
                (data['defaultShelfLifeDays'] as num?)?.toInt(),
              ),
              primaryLocationId: Value(data['primaryLocationId'] as String?),
              imageLocalPath: Value(
                imageChanged ? null : local?.imageLocalPath,
              ),
              imageStoragePath: Value(data['imageStoragePath'] as String?),
              imageUrl: Value(remoteImageUrl),
              imageUpdatedAt: Value(remoteImageUpdatedAt),
              createdAt: _readDateTime(data['createdAt']),
              updatedAt: remoteUpdatedAt,
              syncStatus: const Value('synced'),
            ),
          );
          _addHistoryItem(
            entityType: 'product',
            entityId: doc.id,
            title: name,
            subtitle: '฿${price.toStringAsFixed(2)} · สต็อก $stock',
            direction: 'pull',
          );
          continue;
        }

        await _deleteLocalProductImage(local.imageLocalPath);
        await _syncEntityDao.updateProductImageFields(
          productId: doc.id,
          imageStoragePath: data['imageStoragePath'] as String?,
          imageUrl: remoteImageUrl,
          imageUpdatedAt: remoteImageUpdatedAt,
          clearLocalPath: true,
        );
      }

      if (snapshot.docs.length < pageSize) {
        break;
      }
      query = _firestore
          .collection(_paths.productsCollection())
          .orderBy(FieldPath.documentId)
          .startAfterDocument(snapshot.docs.last)
          .limit(pageSize);
    }

    for (final entry in localById.entries) {
      final local = entry.value;
      if (local.syncStatus == 'pending') {
        continue;
      }
      if (remoteProductIds.contains(entry.key)) {
        continue;
      }
      await _deleteLocalProductImage(local.imageLocalPath);
      await _syncEntityDao.deleteProductById(entry.key);
      _addHistoryItem(
        entityType: 'product',
        entityId: entry.key,
        title: local.name,
        subtitle: 'ลบตามคลาวด์',
        direction: 'pull',
      );
    }
  }

  Future<void> _deleteLocalProductImage(String? localPath) async {
    if (localPath == null || localPath.isEmpty) {
      return;
    }
    try {
      final file = File(localPath);
      if (await file.exists()) {
        await file.delete();
      }
    } on Object {
      // Stale local files must never break product pull.
    }
  }

  bool _remoteImageChanged({
    required Product? local,
    required String? remoteImageUrl,
    required DateTime? remoteImageUpdatedAt,
  }) {
    final remoteHasImage = remoteImageUrl != null && remoteImageUrl.isNotEmpty;
    if (!remoteHasImage) {
      if (local == null) {
        return false;
      }
      final localHasImage =
          (local.imageUrl != null && local.imageUrl!.isNotEmpty) ||
          (local.imageLocalPath != null && local.imageLocalPath!.isNotEmpty);
      return localHasImage;
    }
    if (local == null) {
      return true;
    }
    if (local.imageUrl != remoteImageUrl) {
      return true;
    }
    if (remoteImageUpdatedAt == null) {
      return local.imageUrl == null;
    }
    final localImageUpdatedAt = local.imageUpdatedAt;
    return localImageUpdatedAt == null ||
        _epochSecond(localImageUpdatedAt) < _epochSecond(remoteImageUpdatedAt);
  }

  int _epochSecond(DateTime value) => value.millisecondsSinceEpoch ~/ 1000;

  Map<String, Object?> _productToFirestore(Product product) {
    return {
      'id': product.id,
      'barcode': product.barcode,
      'sku': product.sku,
      'name': product.name,
      'categoryId': product.categoryId,
      'unit': product.unit,
      'price': product.price,
      'cost': product.cost,
      'stock': product.stock,
      'isActive': product.isActive,
      'isQuickKey': product.isQuickKey,
      'isVatable': product.isVatable,
      'earnsPoints': product.earnsPoints,
      'tracksExpiry': product.tracksExpiry,
      'expiryAlertDays': product.expiryAlertDays,
      'defaultShelfLifeDays': product.defaultShelfLifeDays,
      'primaryLocationId': product.primaryLocationId,
      'imageStoragePath': product.imageStoragePath,
      'imageUrl': product.imageUrl,
      'imageUpdatedAt': product.imageUpdatedAt == null
          ? null
          : Timestamp.fromDate(product.imageUpdatedAt!),
      'createdAt': Timestamp.fromDate(product.createdAt),
      'updatedAt': Timestamp.fromDate(product.updatedAt),
    };
  }

  DateTime _readDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is String) {
      return DateTime.parse(value);
    }
    return DateTime.now();
  }

  String _parseCustomerGroup(Object? value) {
    const groups = {'farmer', 'villager', 'student', 'general'};
    final raw = value is String ? value.trim() : '';
    return groups.contains(raw) ? raw : 'general';
  }

  List<Map<String, dynamic>> _decodeLaundry(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    } on Object {
      return const [];
    }
  }

  List<Map<String, dynamic>> _decodeAppliedPromotions(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map) Map<String, dynamic>.from(item),
      ];
    } on Object {
      return const [];
    }
  }

  DateTime? _readNullableDateTime(Object? value) {
    if (value == null) {
      return null;
    }
    return _readDateTime(value);
  }

  String _normalizeImageExtension(String extension) {
    final normalized = extension.toLowerCase();
    if (normalized == '.jpeg' || normalized == '.jpg') {
      return '.jpg';
    }
    if (normalized == '.png' || normalized == '.webp') {
      return normalized;
    }
    return '.jpg';
  }

  void _publish(SyncOverview overview) {
    _overview = overview;
    if (!_statusController.isClosed) {
      _statusController.add(overview.status);
    }
    if (!_overviewController.isClosed) {
      _overviewController.add(overview);
    }
  }
}

class _PushResult {
  const _PushResult({required this.pushedByType, required this.failedCount});

  final Map<String, int> pushedByType;
  final int failedCount;
}
