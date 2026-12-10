import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
import '../../domain/entities/sync_log_entry.dart';
import '../../domain/entities/sync_overview.dart';
import '../../domain/sync_service.dart';
import 'sync_product_image_cache.dart';

@LazySingleton(as: SyncService)
class FirebaseSyncService implements SyncService {
  FirebaseSyncService(
    this._appConfig,
    this._syncOutboxDao,
    this._syncLogDao,
    this._syncEntityDao,
    this._categoryDao,
    this._customerDao,
    this._moneyServiceDao,
    this._productStockByLocationDao,
    this._printProfileRepository,
    this._firestore,
    this._storage,
    this._auth,
    this._connectivity,
    this._productImageCache,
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
    'receipt_settings',
    'money_service_order',
  ];
  static const _salesSilentTrigger = 'sales_silent';

  final AppConfig _appConfig;
  final SyncOutboxDao _syncOutboxDao;
  final SyncLogDao _syncLogDao;
  final SyncEntityDao _syncEntityDao;
  final CategoryDao _categoryDao;
  final CustomerDao _customerDao;
  final MoneyServiceDao _moneyServiceDao;
  final ProductStockByLocationDao _productStockByLocationDao;
  final PrintProfileRepository _printProfileRepository;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;
  final Connectivity _connectivity;
  final SyncProductImageCache _productImageCache;

  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  final StreamController<SyncOverview> _overviewController =
      StreamController<SyncOverview>.broadcast();

  SyncOverview _overview = SyncOverview.initial();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _salesSilentTimer;
  Timer? _connectivityFlushTimer;
  bool _wasOnline = false;
  bool _isFlushing = false;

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
    return _syncLogDao.watchRecent(limit: limit).map(
          (rows) => rows.map(_toLogEntry).toList(growable: false),
        );
  }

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

    await refreshOverview();
  }

  @override
  Future<void> stop() async {
    await _connectivitySub?.cancel();
    _connectivitySub = null;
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

  @override
  Future<void> syncEntityTypes(
    List<String> entityTypes, {
    String? bucketId,
  }) async {
    // Product images: push outbox uploads/deletes only — never pull/download.
    final imagePushOnly = entityTypes.length == 1 &&
        entityTypes.single == 'product_image';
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
    final counts = await _syncOutboxDao.countGroupedByEntityType();
    final pendingSales = _salesSilentEntityTypes.fold<int>(
      0,
      (total, type) => total + (counts[type] ?? 0),
    );
    if (pendingSales == 0) {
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
      ),
    );

    var pushedByType = <String, int>{};
    var failedCount = 0;
    try {
      final pushResult = await _pushOutbox(entityTypes: entityTypes);
      pushedByType = pushResult.pushedByType;
      failedCount = pushResult.failedCount;
      if (pull) {
        await _pullRemote(entityTypes: entityTypes);
      }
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
      _isFlushing = false;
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
    for (final entry in entries) {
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
          case 'loyalty_settings':
            await _pushLoyaltySettings();
          case 'receipt_settings':
            await _pushReceiptSettings();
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
      } on Object catch (error) {
        failedCount++;
        await _syncOutboxDao.recordFailure(entry.id, error.toString());
      }
    }
    return _PushResult(
      pushedByType: pushedByType,
      failedCount: failedCount,
    );
  }

  Future<void> _pushSale(String saleId) async {
    final sale = await _syncEntityDao.findSale(saleId);
    if (sale == null) {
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
            },
          )
          .toList(),
    });

    await _syncEntityDao.markSaleSynced(saleId);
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

      final productId = data['productId'] as String;
      await _syncEntityDao.upsertProductLocationStockFromRemote(
        ProductStockByLocationCompanion.insert(
          id: doc.id,
          productId: productId,
          locationId: data['locationId'] as String,
          quantity: Value((data['quantity'] as num?)?.toInt() ?? 0),
          updatedAt: remoteUpdatedAt,
          syncStatus: const Value('synced'),
        ),
      );
      await _productStockByLocationDao.syncProductStockFromLocations(
        productId,
        fromRemote: true,
      );
    }
  }

  Future<void> _pullProductLocationAssignments() async {
    final snapshot = await _firestore
        .collection(_paths.productLocationAssignmentsCollection())
        .get();
    final localRows = await _syncEntityDao
        .getProductLocationAssignmentsEligibleForPull();
    final localById = {for (final row in localRows) row.id: row};
    final remoteIds = <String>{};

    for (final doc in snapshot.docs) {
      remoteIds.add(doc.id);
      final data = doc.data();
      final local = localById[doc.id];
      if (local != null && local.syncStatus == 'pending') {
        continue;
      }

      final remoteUpdatedAt = _readDateTime(data['updatedAt']);
      if (local != null && !local.updatedAt.isBefore(remoteUpdatedAt)) {
        continue;
      }

      await _syncEntityDao.upsertProductLocationAssignmentFromRemote(
        ProductLocationAssignmentsCompanion.insert(
          id: doc.id,
          productId: data['productId'] as String,
          locationId: data['locationId'] as String,
          updatedAt: remoteUpdatedAt,
          syncStatus: const Value('synced'),
        ),
      );
    }

    for (final local in localRows) {
      if (local.syncStatus == 'pending') {
        continue;
      }
      if (!remoteIds.contains(local.id)) {
        await _syncEntityDao.deleteProductLocationAssignment(local.id);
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
    if (include(const ['storage_location'])) {
      await _pullStorageLocations();
    }
    // Product docs: only when syncing products/stock (image bucket is push-only).
    final wantsProductDocs = types == null ||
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
    if (include(const [
      'customer',
      'customer_points',
      'loyalty_settings',
    ])) {
      await _pullLoyaltySettings();
    }
    if (include(const ['receipt_settings'])) {
      await _pullReceiptSettings();
    }
    if (include(const ['money_service_order', 'money_service_settings'])) {
      await _pullMoneyServiceSettings();
    }
  }

  Future<void> _pushCustomer(String customerId) async {
    final local = await _customerDao.findById(customerId);
    if (local == null) return;

    final ref = _firestore.doc(_paths.customerDoc(customerId));
    final counterRef = _firestore.doc(_paths.customersCounterDoc());
    final needsCode =
        local.code.isEmpty || local.code.startsWith('TMP-');

    await _firestore.runTransaction((tx) async {
      var code = local.code;
      if (needsCode) {
        final counter = await tx.get(counterRef);
        final lastNumber =
            (counter.data()?['lastNumber'] as num?)?.toInt() ?? 0;
        final next = lastNumber + 1;
        code = 'CU${next.toString().padLeft(6, '0')}';
        tx.set(counterRef, {
          'lastNumber': next,
          'lastCustomerId': customerId,
        });
      }
      tx.set(ref, {
        'code': code,
        'name': local.name,
        'phone': local.phone,
        'email': local.email,
        'note': local.note,
        'isActive': local.isActive,
        'pointsBalance': local.pointsBalance,
        'createdAt': Timestamp.fromDate(local.createdAt),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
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
        createdAt: Value(local.createdAt),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value('synced'),
      ),
    );
  }

  Future<void> _pushCustomerPoints(SyncOutboxData entry) async {
    final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    final delta = (payload['delta'] as num?)?.toInt() ?? 0;
    if (delta == 0) return;

    final ref = _firestore.doc(_paths.customerDoc(entry.entityId));
    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;
      final current =
          (snap.data()?['pointsBalance'] as num?)?.toInt() ?? 0;
      final next = (current + delta).clamp(0, 1 << 30);
      tx.update(ref, {
        'pointsBalance': next,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });

    final local = await _customerDao.findById(entry.entityId);
    if (local != null) {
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
          createdAt: Value(local.createdAt),
          updatedAt: Value(local.updatedAt),
          syncStatus: const Value('synced'),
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
    final snapshot =
        await _firestore.collection(_paths.customersCollection()).get();
    for (final doc in snapshot.docs) {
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
          createdAt: _readDateTime(data['createdAt']),
          updatedAt: remoteUpdatedAt,
          syncStatus: const Value('synced'),
        ),
      );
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
    final counterRef = _firestore.doc(_paths.moneyServiceOrdersCounterDoc());

    await _firestore.runTransaction((tx) async {
      final counterSnap = await tx.get(counterRef);
      final lastNumber =
          (counterSnap.data()?['lastNumber'] as num?)?.toInt() ?? 0;
      final seq = order.orderSeq;
      final nextCounter = seq > lastNumber ? seq : lastNumber;
      tx.set(counterRef, {
        'lastNumber': nextCounter,
        'lastOrderId': orderId,
      });
      tx.set(orderRef, {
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

    await _moneyServiceDao.markOrderSynced(orderId);
  }

  Future<void> _pushReceiptSettings() async {
    final profile = await _printProfileRepository.getActiveProfile(
      PrintDocumentKind.receipt,
    );
    final moneyProfile = await _printProfileRepository.getActiveProfile(
      PrintDocumentKind.moneyServiceSlip,
    );
    final transferProfile = await _printProfileRepository.getActiveProfile(
      PrintDocumentKind.transferSlip,
    );
    final saleLayout = profile.receiptLayout ?? ReceiptLayout.defaults();
    final moneyLayout =
        moneyProfile.receiptLayout ?? ReceiptLayout.moneyServiceDefaults();
    final transferLayout =
        transferProfile.receiptLayout ?? ReceiptLayout.transferDefaults();
    await _firestore.doc(_paths.receiptSettingsDoc()).set({
      ...saleLayout.toJson(),
      'sale': saleLayout.toJson(),
      'moneyService': moneyLayout.toJson(),
      'transfer': transferLayout.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _printProfileRepository.markReceiptSettingsSynced(profile.id);
  }

  Future<void> _pullReceiptSettings() async {
    final snap = await _firestore.doc(_paths.receiptSettingsDoc()).get();
    if (!snap.exists) {
      // Seed cloud from tablet so web can edit the same layout.
      await _pushReceiptSettings();
      return;
    }
    final data = snap.data()!;
    final local = await _printProfileRepository.getActiveProfile(
      PrintDocumentKind.receipt,
    );
    if (local.isPendingSync) return;
    final remoteUpdatedAt = _readNullableDateTime(data['updatedAt']);
    if (remoteUpdatedAt == null) return;
    if (!local.updatedAt.isBefore(remoteUpdatedAt)) return;

    final saleRaw = data['sale'];
    final Map<String, dynamic> saleMap;
    if (saleRaw is Map) {
      saleMap = Map<String, dynamic>.from(saleRaw);
    } else {
      saleMap = Map<String, dynamic>.from(data)
        ..remove('sale')
        ..remove('moneyService')
        ..remove('transfer')
        ..remove('updatedAt');
    }

    await _printProfileRepository.applyRemoteReceiptLayout(
      layout: ReceiptLayout.fromJson(saleMap),
      updatedAt: remoteUpdatedAt,
    );

    final moneyRaw = data['moneyService'];
    if (moneyRaw is Map) {
      await _printProfileRepository.applyRemoteMoneyServiceReceiptLayout(
        layout: ReceiptLayout.fromJson(Map<String, dynamic>.from(moneyRaw)),
        updatedAt: remoteUpdatedAt,
      );
    }

    final transferRaw = data['transfer'] ?? data['moneyService'];
    if (transferRaw is Map) {
      await _printProfileRepository.applyRemoteTransferReceiptLayout(
        layout: ReceiptLayout.fromJson(Map<String, dynamic>.from(transferRaw)),
        updatedAt: remoteUpdatedAt,
      );
    }
  }

  Future<void> _pullCategories() async {
    final snapshot = await _firestore
        .collection(_paths.categoriesCollection())
        .get();

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final remoteUpdatedAt = _readDateTime(data['updatedAt']);
      final local = await _categoryDao.findById(doc.id);
      if (local != null && !local.updatedAt.isBefore(remoteUpdatedAt)) {
        continue;
      }

      await _syncEntityDao.upsertCategoryFromRemote(
        CategoriesCompanion.insert(
          id: doc.id,
          name: data['name'] as String? ?? 'ไม่ระบุ',
          sortOrder: Value((data['sortOrder'] as num?)?.toInt() ?? 0),
          createdAt: _readDateTime(data['createdAt']),
          updatedAt: remoteUpdatedAt,
        ),
      );
    }
  }

  Future<void> _pullProducts() async {
    const pageSize = 300;
    final localProducts = await _syncEntityDao.getProductsEligibleForPull();
    final localById = {for (final row in localProducts) row.id: row};
    final imageDownloadIds = <String>{};

    Query<Map<String, dynamic>> query = _firestore
        .collection(_paths.productsCollection())
        .orderBy(FieldPath.documentId)
        .limit(pageSize);

    while (true) {
      final snapshot = await query.get();
      if (snapshot.docs.isEmpty) {
        break;
      }

      for (final doc in snapshot.docs) {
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
        final productBodyChanged =
            local == null || local.updatedAt.isBefore(remoteUpdatedAt);
        final imageChanged = _remoteImageChanged(
          local: local,
          remoteImageUrl: remoteImageUrl,
          remoteImageUpdatedAt: remoteImageUpdatedAt,
        );

        if (!productBodyChanged && !imageChanged) {
          continue;
        }

        if (productBodyChanged) {
          await _syncEntityDao.upsertProductFromRemote(
            ProductsCompanion.insert(
              id: doc.id,
              barcode: Value(data['barcode'] as String?),
              sku: Value(data['sku'] as String?),
              name: data['name'] as String? ?? 'ไม่ระบุ',
              categoryId: Value(data['categoryId'] as String?),
              unit: Value(data['unit'] as String? ?? 'ชิ้น'),
              price: (data['price'] as num?)?.toDouble() ?? 0,
              cost: Value((data['cost'] as num?)?.toDouble()),
              stock: Value((data['stock'] as num?)?.toInt() ?? 0),
              isActive: Value(data['isActive'] as bool? ?? true),
              isQuickKey: Value(data['isQuickKey'] as bool? ?? false),
              isVatable: Value(data['isVatable'] as bool? ?? true),
              tracksExpiry: Value(data['tracksExpiry'] as bool? ?? false),
              expiryAlertDays: Value(
                (data['expiryAlertDays'] as num?)?.toInt(),
              ),
              defaultShelfLifeDays: Value(
                (data['defaultShelfLifeDays'] as num?)?.toInt(),
              ),
              primaryLocationId: Value(data['primaryLocationId'] as String?),
              imageLocalPath: Value(local?.imageLocalPath),
              imageStoragePath: Value(data['imageStoragePath'] as String?),
              imageUrl: Value(remoteImageUrl),
              imageUpdatedAt: Value(remoteImageUpdatedAt),
              createdAt: _readDateTime(data['createdAt']),
              updatedAt: remoteUpdatedAt,
              syncStatus: const Value('synced'),
            ),
          );
          if (imageChanged &&
              remoteImageUrl != null &&
              remoteImageUrl.isNotEmpty) {
            imageDownloadIds.add(doc.id);
          }
          continue;
        }

        await _syncEntityDao.updateProductImageFields(
          productId: doc.id,
          imageStoragePath: data['imageStoragePath'] as String?,
          imageUrl: remoteImageUrl,
          imageUpdatedAt: remoteImageUpdatedAt,
        );
        if (remoteImageUrl != null && remoteImageUrl.isNotEmpty) {
          imageDownloadIds.add(doc.id);
        }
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

    await _downloadProductImages(imageDownloadIds);
  }

  static const _imageDownloadConcurrency = 4;

  Future<void> _downloadProductImages(Iterable<String> productIds) async {
    final ids = productIds.toList(growable: false);
    if (ids.isEmpty) {
      return;
    }
    await _runWithConcurrency(
      ids,
      _imageDownloadConcurrency,
      _downloadProductImage,
    );
  }

  Future<void> _runWithConcurrency<T>(
    List<T> items,
    int concurrency,
    Future<void> Function(T item) work,
  ) async {
    if (items.isEmpty) {
      return;
    }
    final queue = List<T>.from(items);
    var next = 0;
    Future<void> worker() async {
      while (true) {
        late final T item;
        if (next >= queue.length) {
          return;
        }
        item = queue[next];
        next += 1;
        await work(item);
      }
    }

    final workers = concurrency < items.length ? concurrency : items.length;
    await Future.wait(List.generate(workers, (_) => worker()));
  }

  Future<void> _downloadProductImage(String productId) async {
    final product = await _syncEntityDao.findProduct(productId);
    final imageUrl = product?.imageUrl;
    if (product == null || imageUrl == null || imageUrl.isEmpty) {
      return;
    }

    final localPath = await _productImageCache.persistFromUrl(
      productId: productId,
      imageUrl: imageUrl,
    );
    if (localPath == null) {
      return;
    }

    await _syncEntityDao.updateProductImageFields(
      productId: productId,
      imageStoragePath: product.imageStoragePath,
      imageUrl: imageUrl,
      imageUpdatedAt: product.imageUpdatedAt,
      imageLocalPath: localPath,
    );
  }

  bool _remoteImageChanged({
    required Product? local,
    required String? remoteImageUrl,
    required DateTime? remoteImageUpdatedAt,
  }) {
    if (remoteImageUrl == null || remoteImageUrl.isEmpty) {
      return false;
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
        localImageUpdatedAt.isBefore(remoteImageUpdatedAt);
  }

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
  const _PushResult({
    required this.pushedByType,
    required this.failedCount,
  });

  final Map<String, int> pushedByType;
  final int failedCount;
}
