import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_config/app_config.dart';
import 'package:app_database/app_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:common/common.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

import '../../core/firebase/firebase_initializer.dart';
import '../../core/firebase/firestore_paths.dart';
import '../../domain/entities/sync_overview.dart';
import '../../domain/sync_service.dart';

@LazySingleton(as: SyncService)
class FirebaseSyncService implements SyncService {
  FirebaseSyncService(
    this._appConfig,
    this._syncOutboxDao,
    this._syncEntityDao,
    this._categoryDao,
    this._firestore,
    this._storage,
    this._connectivity,
  );

  static const _maxRetries = 5;
  static const _periodicInterval = Duration(minutes: 5);

  final AppConfig _appConfig;
  final SyncOutboxDao _syncOutboxDao;
  final SyncEntityDao _syncEntityDao;
  final CategoryDao _categoryDao;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final Connectivity _connectivity;

  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  final StreamController<SyncOverview> _overviewController =
      StreamController<SyncOverview>.broadcast();

  SyncOverview _overview = SyncOverview.initial();
  Timer? _periodicTimer;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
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
  Future<void> start() async {
    final available = FirebaseInitializer.isAvailable;
    _overview = SyncOverview.initial(isFirebaseAvailable: available);
    if (!available) {
      _publish(_overview);
      return;
    }

    _connectivitySub ??= _connectivity.onConnectivityChanged.listen((_) {
      unawaited(refreshOverview());
      unawaited(syncAll());
    });
    _periodicTimer ??=
        Timer.periodic(_periodicInterval, (_) => unawaited(syncAll()));

    await refreshOverview();
    await syncAll();
  }

  @override
  Future<void> stop() async {
    await _connectivitySub?.cancel();
    _connectivitySub = null;
    _periodicTimer?.cancel();
    _periodicTimer = null;
    _publish(_overview.copyWith(status: SyncStatus.idle, clearSyncingBucket: true));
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
    await _runSync(entityTypes: entityTypes, bucketId: bucketId, pull: false);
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

  Future<void> _runSync({
    required List<String>? entityTypes,
    required String? bucketId,
    required bool pull,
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

    _isFlushing = true;
    _publish(
      _overview.copyWith(
        status: SyncStatus.syncing,
        syncingBucketId: bucketId,
        clearError: true,
      ),
    );

    try {
      await _pushOutbox(entityTypes: entityTypes);
      if (pull) {
        await _pullRemote();
      }
      final counts = await _syncOutboxDao.countGroupedByEntityType();
      final buckets = _buildBuckets(counts);
      final total = buckets.fold<int>(0, (acc, b) => acc + b.pendingCount);
      _publish(
        SyncOverview(
          status: total > 0 ? SyncStatus.pending : SyncStatus.synced,
          isOnline: true,
          isFirebaseAvailable: true,
          totalPending: total,
          buckets: buckets,
          lastSyncedAt: DateTime.now(),
        ),
      );
    } on Object catch (error) {
      final counts = await _syncOutboxDao.countGroupedByEntityType();
      final buckets = _buildBuckets(counts);
      final total = buckets.fold<int>(0, (acc, b) => acc + b.pendingCount);
      _publish(
        SyncOverview(
          status: SyncStatus.error,
          isOnline: await _hasConnectivity(),
          isFirebaseAvailable: true,
          totalPending: total,
          buckets: buckets,
          lastSyncedAt: _overview.lastSyncedAt,
          lastErrorMessage: _friendlyError(error),
        ),
      );
    } finally {
      _isFlushing = false;
    }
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
    final text = error.toString();
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('Network is unreachable') ||
        text.contains('Connection refused')) {
      return 'เชื่อมต่ออินเทอร์เน็ตไม่ได้';
    }
    if (text.contains('PERMISSION_DENIED')) {
      return 'ไม่มีสิทธิ์เขียน Firebase — ตรวจ rules / โปรเจกต์';
    }
    return 'ซิงค์ไม่สำเร็จ ลองใหม่อีกครั้ง';
  }

  Future<bool> _hasConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<void> _pushOutbox({List<String>? entityTypes}) async {
    final entries = await _syncOutboxDao.getPending(
      limit: 200,
      entityTypes: entityTypes,
    );
    for (final entry in entries) {
      if (entry.retryCount >= _maxRetries) {
        continue;
      }

      try {
        switch (entry.entityType) {
          case 'sale':
          case 'sale_void':
            await _pushSale(entry.entityId);
          case 'product':
            await _pushProduct(entry.entityId);
          case 'product_image':
            await _pushProductImage(entry);
          case 'category':
            await _pushCategory(entry.entityId);
          default:
            // Unknown type — drop to avoid blocking the queue forever.
            break;
        }
        await _syncOutboxDao.deleteById(entry.id);
      } on Object catch (error) {
        await _syncOutboxDao.recordFailure(entry.id, error.toString());
      }
    }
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
      'status': sale.status,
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

    await _firestore.doc(_paths.productDoc(productId)).set(
      _productToFirestore(product),
      SetOptions(merge: true),
    );
    await _syncEntityDao.markProductSynced(productId);
  }

  Future<void> _pushCategory(String categoryId) async {
    final category = await _categoryDao.findById(categoryId);
    if (category == null) {
      return;
    }

    await _firestore.doc(_paths.categoryDoc(categoryId)).set({
      'id': category.id,
      'name': category.name,
      'createdAt': Timestamp.fromDate(category.createdAt),
      'updatedAt': Timestamp.fromDate(category.updatedAt),
    });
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
      await _firestore.doc(_paths.productDoc(productId)).set(
        {
          'imageStoragePath': null,
          'imageUrl': null,
          'imageUpdatedAt': null,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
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
    final storagePath =
        _paths.productImageStoragePath(productId, extension);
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
      await _firestore.doc(_paths.productDoc(productId)).set(
        _productToFirestore(refreshed),
        SetOptions(merge: true),
      );
    }
  }

  Future<void> _pullRemote() async {
    await _pullCategories();
    await _pullProducts();
  }

  Future<void> _pullCategories() async {
    final snapshot =
        await _firestore.collection(_paths.categoriesCollection()).get();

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
          createdAt: _readDateTime(data['createdAt']),
          updatedAt: remoteUpdatedAt,
        ),
      );
    }
  }

  Future<void> _pullProducts() async {
    final snapshot =
        await _firestore.collection(_paths.productsCollection()).get();
    final localProducts = await _syncEntityDao.getProductsEligibleForPull();
    final localById = {for (final row in localProducts) row.id: row};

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
          imageLocalPath: Value(local?.imageLocalPath),
          imageStoragePath: Value(data['imageStoragePath'] as String?),
          imageUrl: Value(data['imageUrl'] as String?),
          imageUpdatedAt: Value(_readNullableDateTime(data['imageUpdatedAt'])),
          createdAt: _readDateTime(data['createdAt']),
          updatedAt: remoteUpdatedAt,
          syncStatus: const Value('synced'),
        ),
      );
    }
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
