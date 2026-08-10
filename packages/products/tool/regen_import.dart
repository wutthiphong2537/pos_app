import 'dart:io';
import 'package:excel/excel.dart';

String cellToString(CellValue? val) {
  if (val == null) return '';
  return switch (val) {
    TextCellValue(:final value) => value.toString(),
    IntCellValue(:final value) => value.toString(),
    DoubleCellValue(:final value) => value.toString(),
    BoolCellValue(:final value) => value.toString(),
    _ => val.toString(),
  };
}

String? cellText(List<Data?> row, Map<String, int> hmap, String key) {
  final idx = hmap[key];
  if (idx == null || idx >= row.length) return null;
  final s = cellToString(row[idx]?.value).trim();
  return s.isEmpty ? null : s;
}

double? cellDouble(List<Data?> row, Map<String, int> hmap, String key) {
  final idx = hmap[key];
  if (idx == null || idx >= row.length) return null;
  final val = row[idx]?.value;
  if (val == null) return null;
  return switch (val) {
    IntCellValue(:final value) => value.toDouble(),
    DoubleCellValue(:final value) => value,
    TextCellValue(:final value) => double.tryParse(value.toString()),
    _ => double.tryParse(val.toString()),
  };
}

String inferCategory(String name) {
  final n = name.toLowerCase();
  bool has(List<String> keys) => keys.any(n.contains);
  if (has(['ผ้าอนามัย', 'โซฟี', 'whisper'])) return 'ของใช้ส่วนตัว';
  if (has(['ผ้าอ้อม', 'เบบี้', 'baby', 'เบบี้ออย'])) return 'แม่และเด็ก';
  if (has(['แชมพู', 'ครีมนวด', 'เฮดแอน', 'ซันซิล', 'แพนทีน'])) return 'แชมพูและดูแลผม';
  if (has(['ยาสีฟัน', 'แปรงสีฟัน', 'คอลเกต'])) return 'ดูแลช่องปาก';
  if (has(['สบู่', 'ครีมอาบน้ำ', 'โลชั่น', 'กันแดด'])) return 'อาบน้ำและผิวพรรณ';
  if (has(['ทิชชู่', 'กระดาษทิชชู', 'กระดาษชำระ', 'ผ้าเปียก'])) return 'กระดาษและทิชชู่';
  if (has(['ผงซักฟอก', 'น้ำยาซัก', 'ปรับผ้านุ่ม', 'บรีส', 'เปา', 'ดาวน์นี่'])) return 'ซักผ้า';
  if (has(['น้ำยาล้างจาน', 'ทำความสะอาด', 'ไฮเตอร์', 'วิกซอล'])) return 'ทำความสะอาดบ้าน';
  if (has(['น้ำดื่ม', 'น้ำแร่', 'น้ำเปล่า'])) return 'น้ำดื่ม';
  if (has(['โค้ก', 'เป๊ปซี่', 'แฟนต้า', 'โออิชิ', 'ชาเขียว', 'น้ำผลไม้', 'เรดบูล', 'กระทิงแดง', 'ลิโพ', 'อิชิตัน'])) {
    return 'เครื่องดื่ม';
  }
  if (has(['นม', 'โฟร์โมสต์', 'ดัชมิลล์', 'เมจิ'])) return 'นม';
  if (has(['มาม่า', 'ไวไว', 'ยำยำ', 'นิสชิน', 'บะหมี่', 'โจ๊ก'])) return 'บะหมี่และอาหารสำเร็จรูป';
  if (has(['ข้าวสาร', 'น้ำมันพืช', 'ซีอิ๊ว', 'น้ำปลา', 'น้ำตาล', 'เกลือ'])) return 'เครื่องปรุงและของแห้ง';
  if (has(['ขนม', 'โดโซะ', 'เลย์', 'โปเต้', 'ทาโร่', 'บิสกิต', 'ช็อกโก', 'ลูกอม', 'เกร็ดขนมปัง'])) {
    return 'ขนมและของว่าง';
  }
  if (has(['กาแฟ', 'nescafe', 'มอคโคน่า', 'เบอร์ดี้', 'โอวัลติน', 'ไมโล'])) return 'เครื่องดื่มผง';
  if (has(['ยา', 'พารา', 'พลาสเตอร์', 'สำลี', 'แอลกอฮอล์', 'หน้ากากอนามัย'])) return 'ยาและเวชภัณฑ์';
  if (has(['ถ่าน', 'หลอดไฟ', 'ถุงขยะ'])) return 'ของใช้ในบ้าน';
  if (has(['ไอศกรีม', 'แช่แข็ง'])) return 'อาหารแช่เย็น/แช่แข็ง';
  return 'สินค้าทั่วไป';
}

void writeHeaders(Sheet sheet, List<String> headers) {
  for (var i = 0; i < headers.length; i++) {
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).value =
        TextCellValue(headers[i]);
  }
}

void main() {
  const headers = [
    'barcode', 'sku', 'name', 'category', 'unit', 'price', 'cost', 'stock', 'is_active',
  ];

  final src = Excel.decodeBytes(
    File('/Users/wutthiphong.thu/Downloads/export_product_all_31_10_2025.xlsx')
        .readAsBytesSync(),
  );
  final srcSheet = src.tables.values.first;
  final hmap = <String, int>{};
  final headerRow = srcSheet.row(0);
  for (var i = 0; i < headerRow.length; i++) {
    final v = cellToString(headerRow[i]?.value).trim().toLowerCase();
    if (v.isNotEmpty) hmap[v] = i;
  }

  final out = Excel.createExcel();
  final def = out.getDefaultSheet();
  if (def != null) out.delete(def);
  final outSheet = out['products'];
  writeHeaders(outSheet, headers);

  final cats = <String, int>{};
  var rowOut = 1;
  for (var r = 1; r < srcSheet.maxRows; r++) {
    final row = srcSheet.row(r);
    final name = cellText(row, hmap, 'product name');
    if (name == null) continue;
    final code = cellText(row, hmap, 'product code') ?? '';
    if (code.isEmpty) continue;
    final cost = cellDouble(row, hmap, 'cost') ?? 0;
    final price = cellDouble(row, hmap, 'price') ?? 0;
    final btype = cellDouble(
      row,
      hmap,
      'barcode type (1=product code, 2=custom code)',
    );
    var barcode = cellText(row, hmap, 'custom barcode id') ?? '';
    if (barcode.isEmpty && btype == 1) barcode = code;
    final cat = inferCategory(name);
    cats[cat] = (cats[cat] ?? 0) + 1;

    outSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowOut))
        .value = TextCellValue(barcode);
    outSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowOut))
        .value = TextCellValue(code);
    outSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowOut))
        .value = TextCellValue(name);
    outSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowOut))
        .value = TextCellValue(cat);
    outSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowOut))
        .value = TextCellValue('ชิ้น');
    outSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowOut))
        .value = DoubleCellValue(price);
    outSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: rowOut))
        .value = DoubleCellValue(cost);
    outSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: rowOut))
        .value = const IntCellValue(0);
    outSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: rowOut))
        .value = TextCellValue('true');
    rowOut++;
  }

  final bytes = out.encode()!;
  final check = Excel.decodeBytes(bytes);
  print('products decode ok rows=${check.tables['products']?.maxRows}');

  File('/Users/wutthiphong.thu/Downloads/products_from_export_2025-10-31.xlsx')
      .writeAsBytesSync(bytes);
  File('/Users/wutthiphong.thu/dohome/mobile/flutter/pos_app/docs/templates/products_from_export_2025-10-31.xlsx')
      .writeAsBytesSync(bytes);

  final catExcel = Excel.createExcel();
  final cd = catExcel.getDefaultSheet();
  if (cd != null) catExcel.delete(cd);
  final catSheet = catExcel['categories'];
  catSheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).value =
      TextCellValue('name');
  catSheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 0)).value =
      TextCellValue('product_count');
  var ci = 1;
  final sorted = cats.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  for (final e in sorted) {
    catSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: ci))
        .value = TextCellValue(e.key);
    catSheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: ci))
        .value = IntCellValue(e.value);
    ci++;
  }
  final catBytes = catExcel.encode()!;
  Excel.decodeBytes(catBytes);
  File('/Users/wutthiphong.thu/Downloads/categories_from_export_2025-10-31.xlsx')
      .writeAsBytesSync(catBytes);
  File('/Users/wutthiphong.thu/dohome/mobile/flutter/pos_app/docs/templates/categories_from_export_2025-10-31.xlsx')
      .writeAsBytesSync(catBytes);

  final tmpl = Excel.createExcel();
  final td = tmpl.getDefaultSheet();
  if (td != null) tmpl.delete(td);
  final ts = tmpl['products'];
  writeHeaders(ts, headers);
  ts.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1)).value =
      TextCellValue('8850999123456');
  ts.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 1)).value =
      TextCellValue('SKU-001');
  ts.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: 1)).value =
      TextCellValue('น้ำดื่ม 600ml');
  ts.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: 1)).value =
      TextCellValue('เครื่องดื่ม');
  ts.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: 1)).value =
      TextCellValue('ขวด');
  ts.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: 1)).value =
      const DoubleCellValue(15);
  ts.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: 1)).value =
      const DoubleCellValue(10.5);
  ts.cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 1)).value =
      const IntCellValue(100);
  ts.cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: 1)).value =
      TextCellValue('true');
  final tmplBytes = tmpl.encode()!;
  Excel.decodeBytes(tmplBytes);
  File('/Users/wutthiphong.thu/dohome/mobile/flutter/pos_app/docs/templates/products_template.xlsx')
      .writeAsBytesSync(tmplBytes);
  File('/Users/wutthiphong.thu/Downloads/products_template.xlsx')
      .writeAsBytesSync(tmplBytes);

  print('done products=${rowOut - 1} cats=${cats.length}');
}
