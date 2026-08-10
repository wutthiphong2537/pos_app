import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:products/data/excel/product_excel_codec.dart';

void main() {
  final xlsx = File('/Users/wutthiphong.thu/Downloads/products_from_export_2025-10-31.xlsx')
      .readAsBytesSync();
  final codec = ProductExcelCodec();
  final rows = codec.parseRows(Uint8List.fromList(xlsx), fileName: 'x.xlsx');
  print('parsed from xlsx: ${rows.length}');

  final buf = StringBuffer();
  buf.writeln('barcode,sku,name,category,unit,price,cost,stock,is_active');
  String esc(String? v) {
    final s = v ?? '';
    if (s.contains(',') || s.contains('"') || s.contains('\n')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }
  for (final r in rows) {
    buf.writeln([
      esc(r.barcode),
      esc(r.sku),
      esc(r.name),
      esc(r.category),
      esc(r.unit),
      r.price?.toString() ?? '',
      r.cost?.toString() ?? '',
      r.stock?.toString() ?? '0',
      r.isActive == false ? 'false' : 'true',
    ].join(','));
  }
  final csvBytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(buf.toString())]);
  File('/Users/wutthiphong.thu/Downloads/products_from_export_2025-10-31.csv')
      .writeAsBytesSync(csvBytes);
  File('/Users/wutthiphong.thu/dohome/mobile/flutter/pos_app/docs/templates/products_from_export_2025-10-31.csv')
      .writeAsBytesSync(csvBytes);

  final tmpl = codec.writeTemplateCsv();
  File('/Users/wutthiphong.thu/Downloads/products_template.csv').writeAsBytesSync(tmpl);
  File('/Users/wutthiphong.thu/dohome/mobile/flutter/pos_app/docs/templates/products_template.csv')
      .writeAsBytesSync(tmpl);

  final parsedCsv = codec.parseRows(csvBytes, fileName: 'products.csv');
  print('parsed from csv: ${parsedCsv.length}');
  print('template csv rows: ${codec.parseRows(tmpl, fileName: 't.csv').length}');
}
