class SyncLogEntry {
  const SyncLogEntry({
    required this.id,
    required this.startedAt,
    required this.finishedAt,
    required this.trigger,
    required this.didPull,
    required this.status,
    required this.pushedByType,
    required this.failedCount,
    this.errorMessage,
  });

  final String id;
  final DateTime startedAt;
  final DateTime finishedAt;

  /// `all`, bucket id เช่น `products`/`sales`, หรือ `sales_silent`
  final String trigger;
  final bool didPull;

  /// `success` | `failure`
  final String status;
  final Map<String, int> pushedByType;
  final int failedCount;
  final String? errorMessage;

  bool get isSuccess => status == 'success';

  int get totalPushed => pushedByType.values.fold<int>(0, (acc, n) => acc + n);

  String get triggerLabel => switch (trigger) {
    'all' => 'ซิงค์ทั้งหมด',
    'products' => 'สินค้า',
    'categories' => 'หมวดหมู่',
    'storageLocations' => 'ตำแหน่งจัดเก็บ',
    'sales' => 'บิล',
    'sales_silent' => 'บิล (อัตโนมัติ)',
    'productImages' => 'รูปสินค้า',
    'customers' => 'สมาชิก/แต้ม',
    'coupons' => 'คูปอง',
    'moneyServices' => 'บริการเงิน',
    'settings' => 'ตั้งค่าใบเสร็จ',
    _ => trigger,
  };

  static String labelForEntityType(String type) => switch (type) {
    'sale' => 'บิลขาย',
    'sale_void' => 'ยกเลิกบิล',
    'product' => 'สินค้า',
    'product_stock' => 'สต็อกสินค้า',
    'product_image' => 'รูปสินค้า',
    'category' => 'หมวดหมู่',
    'product_batch' => 'ล็อตสินค้า',
    'storage_location' => 'ตำแหน่งจัดเก็บ',
    'product_stock_by_location' => 'สต็อกตามตำแหน่ง',
    'product_location_assignment' => 'ผูกตำแหน่งสินค้า',
    'coupon' => 'คูปอง',
    'coupon_redemption' => 'ใช้/คืนคูปอง',
    _ => type,
  };

  /// เช่น "บิลขาย 2, สินค้า 1 · ดึงจากคลาวด์"
  String get summaryText {
    final parts = <String>[];
    if (pushedByType.isNotEmpty) {
      final sorted = pushedByType.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      parts.add(
        sorted.map((e) => '${labelForEntityType(e.key)} ${e.value}').join(', '),
      );
    } else {
      parts.add('ไม่มีรายการส่งขึ้น');
    }
    if (didPull) {
      parts.add('ดึงจากคลาวด์');
    }
    if (failedCount > 0) {
      parts.add('ล้มเหลว $failedCount รายการ');
    }
    return parts.join(' · ');
  }
}
