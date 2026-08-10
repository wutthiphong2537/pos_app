import 'dart:io';
import 'package:excel/excel.dart';

void main(List<String> args) {
  final path = args.isEmpty
      ? '/Users/wutthiphong.thu/Downloads/products_from_export_2025-10-31.xlsx'
      : args.first;
  final bytes = File(path).readAsBytesSync();
  print('file=$path bytes=${bytes.length}');
  try {
    final excel = Excel.decodeBytes(bytes);
    print('tables.isEmpty=${excel.tables.isEmpty}');
    print('keys=${excel.tables.keys.toList()}');
    for (final e in excel.tables.entries) {
      print('sheet=${e.key} maxRows=${e.value.maxRows} maxCols=${e.value.maxColumns}');
      if (e.value.maxRows > 0) {
        print('  row0=${e.value.row(0).map((c) => c?.value).toList()}');
      }
    }
  } catch (e, st) {
    print('DECODE ERROR: $e');
    print(st);
  }
}
