enum ProductExportColumn {
  barcode('barcode', 'บาร์โค้ด'),
  sku('sku', 'SKU'),
  name('name', 'ชื่อสินค้า'),
  category('category', 'หมวดหมู่'),
  unit('unit', 'หน่วย'),
  price('price', 'ราคาขาย'),
  cost('cost', 'ต้นทุน'),
  stock('stock', 'สต็อก'),
  isActive('is_active', 'เปิดขาย'),
  tracksExpiry('tracks_expiry', 'ติดตามอายุ'),
  expiryAlertDays('expiry_alert_days', 'แจ้งเตือนอายุ (วัน)'),
  defaultShelfLifeDays('default_shelf_life_days', 'อายุเก็บ (วัน)');

  const ProductExportColumn(this.key, this.label);

  final String key;
  final String label;

  static const defaults = ProductExportColumn.values;
}
