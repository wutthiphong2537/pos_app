import 'package:common/common.dart';

class SyncEntityBucket {
  const SyncEntityBucket({
    required this.id,
    required this.label,
    required this.entityTypes,
    required this.pendingCount,
  });

  /// UI id: products | categories | sales | productImages
  final String id;
  final String label;
  final List<String> entityTypes;
  final int pendingCount;

  bool get hasPending => pendingCount > 0;
}

class SyncBucketProgress {
  const SyncBucketProgress({
    required this.bucketId,
    required this.processed,
    required this.total,
  });

  final String bucketId;
  final int processed;
  final int total;

  double? get fraction =>
      total > 0 ? (processed / total).clamp(0.0, 1.0) : null;
}

class SyncOverview {
  const SyncOverview({
    required this.status,
    required this.isOnline,
    required this.isFirebaseAvailable,
    required this.totalPending,
    required this.buckets,
    this.lastSyncedAt,
    this.lastErrorMessage,
    this.syncingBucketId,
    this.progress,
  });

  final SyncStatus status;
  final bool isOnline;
  final bool isFirebaseAvailable;
  final int totalPending;
  final List<SyncEntityBucket> buckets;
  final DateTime? lastSyncedAt;
  final String? lastErrorMessage;

  /// When a single-bucket sync is running.
  final String? syncingBucketId;

  /// Live item-level progress for the currently syncing bucket.
  final SyncBucketProgress? progress;

  bool get isSyncing => status == SyncStatus.syncing;

  static const emptyBuckets = <SyncEntityBucket>[
    SyncEntityBucket(
      id: 'products',
      label: 'สินค้า',
      entityTypes: ['product', 'product_stock'],
      pendingCount: 0,
    ),
    SyncEntityBucket(
      id: 'categories',
      label: 'หมวดหมู่',
      entityTypes: ['category'],
      pendingCount: 0,
    ),
    SyncEntityBucket(
      id: 'storageLocations',
      label: 'ตำแหน่งจัดเก็บ',
      entityTypes: ['storage_location'],
      pendingCount: 0,
    ),
    SyncEntityBucket(
      id: 'sales',
      label: 'บิล',
      entityTypes: ['sale', 'sale_void'],
      pendingCount: 0,
    ),
    SyncEntityBucket(
      id: 'moneyServices',
      label: 'บริการเงิน',
      entityTypes: ['money_service_order', 'money_service_settings'],
      pendingCount: 0,
    ),
    SyncEntityBucket(
      id: 'customers',
      label: 'สมาชิก/แต้ม',
      entityTypes: [
        'customer',
        'customer_points',
        'loyalty_settings',
        'manual_discount_settings',
        'promotion',
      ],
      pendingCount: 0,
    ),
    SyncEntityBucket(
      id: 'coupons',
      label: 'คูปอง',
      entityTypes: ['coupon', 'coupon_redemption'],
      pendingCount: 0,
    ),
    SyncEntityBucket(
      id: 'settings',
      label: 'ตั้งค่าใบเสร็จ',
      entityTypes: ['receipt_settings'],
      pendingCount: 0,
    ),
    SyncEntityBucket(
      id: 'productImages',
      label: 'รูปสินค้า',
      entityTypes: ['product_image'],
      pendingCount: 0,
    ),
  ];

  factory SyncOverview.initial({bool isFirebaseAvailable = false}) {
    return SyncOverview(
      status: SyncStatus.idle,
      isOnline: true,
      isFirebaseAvailable: isFirebaseAvailable,
      totalPending: 0,
      buckets: emptyBuckets,
    );
  }

  SyncOverview copyWith({
    SyncStatus? status,
    bool? isOnline,
    bool? isFirebaseAvailable,
    int? totalPending,
    List<SyncEntityBucket>? buckets,
    DateTime? lastSyncedAt,
    String? lastErrorMessage,
    String? syncingBucketId,
    SyncBucketProgress? progress,
    bool clearError = false,
    bool clearSyncingBucket = false,
    bool clearProgress = false,
  }) {
    return SyncOverview(
      status: status ?? this.status,
      isOnline: isOnline ?? this.isOnline,
      isFirebaseAvailable: isFirebaseAvailable ?? this.isFirebaseAvailable,
      totalPending: totalPending ?? this.totalPending,
      buckets: buckets ?? this.buckets,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastErrorMessage: clearError
          ? null
          : lastErrorMessage ?? this.lastErrorMessage,
      syncingBucketId: clearSyncingBucket
          ? null
          : syncingBucketId ?? this.syncingBucketId,
      progress: clearProgress ? null : progress ?? this.progress,
    );
  }
}
