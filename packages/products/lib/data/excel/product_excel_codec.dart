import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/product_entity.dart';
import '../../domain/entities/product_export_column.dart';
import '../../domain/entities/product_import_row.dart';

@lazySingleton
class ProductExcelCodec {
  static const _sheetName = 'products';
  static const _headers = [
    'barcode',
    'sku',
    'name',
    'category',
    'unit',
    'price',
    'cost',
    'stock',
    'is_active',
    'tracks_expiry',
    'expiry_alert_days',
    'default_shelf_life_days',
  ];

  static const _importErrorHeaders = [
    'row_number',
    'barcode',
    'sku',
    'name',
    'error',
  ];

  static const _headerAliases = <String, List<String>>{
    'barcode': ['barcode', 'บาร์โค้ด', 'bar code'],
    'sku': ['sku', 'รหัสสินค้า', 'รหัส'],
    'name': ['name', 'ชื่อ', 'ชื่อสินค้า', 'product name'],
    'category': ['category', 'หมวด', 'หมวดหมู่'],
    'unit': ['unit', 'หน่วย'],
    'price': ['price', 'ราคา', 'ราคาขาย'],
    'cost': ['cost', 'ต้นทุน'],
    'stock': ['stock', 'สต็อก', 'คงเหลือ'],
    'is_active': ['is_active', 'active', 'เปิดขาย', 'ใช้งาน'],
    'tracks_expiry': ['tracks_expiry', 'ติดตามอายุ', 'หมดอายุ'],
    'expiry_alert_days': ['expiry_alert_days', 'แจ้งเตือนอายุ', 'alert_days'],
    'default_shelf_life_days': [
      'default_shelf_life_days',
      'อายุเก็บ',
      'shelf_life_days',
    ],
  };

  List<ProductImportRow> parseRows(
    Uint8List bytes, {
    String? fileName,
  }) {
    if (bytes.isEmpty) {
      throw const FormatException('ไฟล์ว่างเปล่า');
    }

    final extension = _extensionOf(fileName);
    if (extension == 'csv') {
      return _parseCsvRows(bytes);
    }

    return _parseExcelRows(bytes);
  }

  List<ProductImportRow> _parseExcelRows(Uint8List bytes) {
    final Excel excel;
    try {
      excel = Excel.decodeBytes(bytes);
    } catch (_) {
      throw const FormatException(
        'อ่านไฟล์ Excel ไม่ได้ — ลองบันทึกเป็น .csv หรือใช้ Template จากแอป',
      );
    }

    if (excel.tables.isEmpty) {
      throw const FormatException('ไฟล์ Excel ไม่มี sheet');
    }

    final sheet = excel.tables['products'] ??
        excel.tables['สินค้า'] ??
        excel.tables.values.first;
    if (sheet.maxRows == 0) {
      throw const FormatException('ไฟล์ Excel ว่างเปล่า');
    }

    final headerValues = sheet
        .row(0)
        .map(_cellToString)
        .toList(growable: false);
    final columnMap = _mapHeaderValues(headerValues);
    _ensureNameColumn(columnMap);

    final rows = <ProductImportRow>[];
    for (var rowIndex = 1; rowIndex < sheet.maxRows; rowIndex++) {
      final cells = sheet.row(rowIndex);
      if (cells.isEmpty) {
        continue;
      }

      final values = cells.map(_cellToString).toList(growable: false);
      final row = _rowFromValues(
        rowNumber: rowIndex + 1,
        values: values,
        columnMap: columnMap,
      );
      if (!row.isEmpty) {
        rows.add(row);
      }
    }

    return _limitRows(rows);
  }

  List<ProductImportRow> _parseCsvRows(Uint8List bytes) {
    final text = _decodeCsvText(bytes);
    final lines = _splitCsvLines(text);
    if (lines.isEmpty) {
      throw const FormatException('ไฟล์ CSV ว่างเปล่า');
    }

    final delimiter = _detectDelimiter(lines.first);
    final headerValues = _parseCsvLine(lines.first, delimiter);
    final columnMap = _mapHeaderValues(headerValues);
    _ensureNameColumn(columnMap);

    final rows = <ProductImportRow>[];
    for (var index = 1; index < lines.length; index++) {
      final line = lines[index].trim();
      if (line.isEmpty) {
        continue;
      }

      final values = _parseCsvLine(lines[index], delimiter);
      final row = _rowFromValues(
        rowNumber: index + 1,
        values: values,
        columnMap: columnMap,
      );
      if (!row.isEmpty) {
        rows.add(row);
      }
    }

    return _limitRows(rows);
  }

  ProductImportRow _rowFromValues({
    required int rowNumber,
    required List<String?> values,
    required Map<String, int> columnMap,
  }) {
    return ProductImportRow(
      rowNumber: rowNumber,
      barcode: _readMappedText(values, columnMap['barcode']),
      sku: _readMappedText(values, columnMap['sku']),
      name: _readMappedText(values, columnMap['name']),
      category: _readMappedText(values, columnMap['category']),
      unit: _readMappedText(values, columnMap['unit']),
      price: _readMappedDouble(values, columnMap['price']),
      cost: _readMappedDouble(values, columnMap['cost']),
      stock: _readMappedInt(values, columnMap['stock']),
      isActive: _readMappedBool(values, columnMap['is_active']),
      tracksExpiry: _readMappedBool(values, columnMap['tracks_expiry']),
      expiryAlertDays: _readMappedInt(values, columnMap['expiry_alert_days']),
      defaultShelfLifeDays:
          _readMappedInt(values, columnMap['default_shelf_life_days']),
    );
  }

  Uint8List writeProducts(
    List<ProductEntity> products, {
    List<ProductExportColumn> columns = ProductExportColumn.defaults,
  }) {
    final selected = columns.isEmpty ? ProductExportColumn.defaults : columns;
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.delete(defaultSheet);
    }
    final sheet = excel[_sheetName];
    _writeSelectedHeader(sheet, selected);

    for (var index = 0; index < products.length; index++) {
      final product = products[index];
      final rowIndex = index + 1;
      for (var columnIndex = 0; columnIndex < selected.length; columnIndex++) {
        sheet
            .cell(
              CellIndex.indexByColumnRow(
                columnIndex: columnIndex,
                rowIndex: rowIndex,
              ),
            )
            .value = _exportCellValue(product, selected[columnIndex]);
      }
    }

    return Uint8List.fromList(excel.encode()!);
  }

  Uint8List writeImportErrors(
    List<({int rowNumber, ProductImportRow? row, String message})> errors,
  ) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.delete(defaultSheet);
    }
    final sheet = excel['import_errors'];
    for (var index = 0; index < _importErrorHeaders.length; index++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: index, rowIndex: 0))
          .value = TextCellValue(_importErrorHeaders[index]);
    }

    for (var index = 0; index < errors.length; index++) {
      final entry = errors[index];
      final row = entry.row;
      final rowIndex = index + 1;
      final values = [
        entry.rowNumber.toString(),
        row?.barcode ?? '',
        row?.sku ?? '',
        row?.name ?? '',
        entry.message,
      ];
      for (var columnIndex = 0; columnIndex < values.length; columnIndex++) {
        sheet
            .cell(
              CellIndex.indexByColumnRow(
                columnIndex: columnIndex,
                rowIndex: rowIndex,
              ),
            )
            .value = TextCellValue(values[columnIndex]);
      }
    }

    return Uint8List.fromList(excel.encode()!);
  }

  CellValue _exportCellValue(ProductEntity product, ProductExportColumn column) {
    return switch (column) {
      ProductExportColumn.barcode => TextCellValue(product.barcode ?? ''),
      ProductExportColumn.sku => TextCellValue(product.sku ?? ''),
      ProductExportColumn.name => TextCellValue(product.name),
      ProductExportColumn.category => TextCellValue(product.categoryName ?? ''),
      ProductExportColumn.unit => TextCellValue(product.unit),
      ProductExportColumn.price => DoubleCellValue(product.price),
      ProductExportColumn.cost => DoubleCellValue(product.cost ?? 0),
      ProductExportColumn.stock => IntCellValue(product.stock),
      ProductExportColumn.isActive =>
        TextCellValue(product.isActive ? 'true' : 'false'),
      ProductExportColumn.tracksExpiry =>
        TextCellValue(product.tracksExpiry ? 'true' : 'false'),
      ProductExportColumn.expiryAlertDays =>
        IntCellValue(product.expiryAlertDays ?? 0),
      ProductExportColumn.defaultShelfLifeDays =>
        IntCellValue(product.defaultShelfLifeDays ?? 0),
    };
  }

  void _writeSelectedHeader(Sheet sheet, List<ProductExportColumn> columns) {
    for (var index = 0; index < columns.length; index++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: index, rowIndex: 0))
          .value = TextCellValue(columns[index].key);
    }
  }

  Uint8List writeTemplate() {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null) {
      excel.delete(defaultSheet);
    }
    final sheet = excel[_sheetName];
    _writeHeader(sheet);

    sheet
      ..cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1))
          .value = TextCellValue('8850999123456')
      ..cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 1))
          .value = TextCellValue('SKU-001')
      ..cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: 1))
          .value = TextCellValue('น้ำดื่ม 600ml')
      ..cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: 1))
          .value = TextCellValue('เครื่องดื่ม')
      ..cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: 1))
          .value = TextCellValue('ขวด')
      ..cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: 1))
          .value = const DoubleCellValue(15)
      ..cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: 1))
          .value = const DoubleCellValue(10.5)
      ..cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 1))
          .value = const IntCellValue(100)
      ..cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: 1))
          .value = TextCellValue('true');

    return Uint8List.fromList(excel.encode()!);
  }

  Uint8List writeTemplateCsv() {
    final buffer = StringBuffer()
      ..writeln(_headers.join(','))
      ..writeln(
        [
          '8850999123456',
          'SKU-001',
          _csvEscape('น้ำดื่ม 600ml'),
          _csvEscape('เครื่องดื่ม'),
          _csvEscape('ขวด'),
          '15',
          '10.5',
          '100',
          'true',
        ].join(','),
      );
    // UTF-8 BOM helps Excel open Thai CSV correctly.
    return Uint8List.fromList([
      0xEF,
      0xBB,
      0xBF,
      ...utf8.encode(buffer.toString()),
    ]);
  }

  void _writeHeader(Sheet sheet) {
    for (var index = 0; index < _headers.length; index++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: index, rowIndex: 0))
          .value = TextCellValue(_headers[index]);
    }
  }

  Map<String, int> _mapHeaderValues(List<String?> headerRow) {
    final columnMap = <String, int>{};
    for (var index = 0; index < headerRow.length; index++) {
      final raw = headerRow[index]?.trim().toLowerCase();
      if (raw == null || raw.isEmpty) {
        continue;
      }

      for (final entry in _headerAliases.entries) {
        if (entry.value.any((alias) => alias.toLowerCase() == raw)) {
          columnMap.putIfAbsent(entry.key, () => index);
        }
      }
    }
    return columnMap;
  }

  void _ensureNameColumn(Map<String, int> columnMap) {
    if (!columnMap.containsKey('name')) {
      throw const FormatException(
        'ไม่พบคอลัมน์ชื่อสินค้า (name) — ตรวจ header แถวแรก',
      );
    }
  }

  List<ProductImportRow> _limitRows(List<ProductImportRow> rows) {
    if (rows.length > 10000) {
      throw const FormatException('ไฟล์มีมากกว่า 10,000 แถว');
    }
    return rows;
  }

  String? _readMappedText(List<String?> values, int? columnIndex) {
    if (columnIndex == null || columnIndex >= values.length) {
      return null;
    }
    final value = values[columnIndex]?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  double? _readMappedDouble(List<String?> values, int? columnIndex) {
    final text = _readMappedText(values, columnIndex);
    if (text == null) {
      return null;
    }
    final normalized = text.replaceAll(',', '');
    return double.tryParse(normalized);
  }

  int? _readMappedInt(List<String?> values, int? columnIndex) {
    return _readMappedDouble(values, columnIndex)?.round();
  }

  bool? _readMappedBool(List<String?> values, int? columnIndex) {
    final text = _readMappedText(values, columnIndex)?.toLowerCase();
    if (text == null) {
      return null;
    }
    if (const {'true', '1', 'yes', 'y', 'ใช่'}.contains(text)) {
      return true;
    }
    if (const {'false', '0', 'no', 'n', 'ไม่'}.contains(text)) {
      return false;
    }
    return null;
  }

  String? _cellToString(Data? cell) {
    if (cell == null || cell.value == null) {
      return null;
    }

    return switch (cell.value) {
      TextCellValue(:final value) => value.toString(),
      IntCellValue(:final value) => value.toString(),
      DoubleCellValue(:final value) => value.toString(),
      BoolCellValue(:final value) => value.toString(),
      _ => cell.value.toString(),
    };
  }

  String _extensionOf(String? fileName) {
    if (fileName == null || fileName.isEmpty) {
      return '';
    }
    final dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) {
      return '';
    }
    return fileName.substring(dot + 1).toLowerCase();
  }

  String _decodeCsvText(Uint8List bytes) {
    var start = 0;
    if (bytes.length >= 3 &&
        bytes[0] == 0xEF &&
        bytes[1] == 0xBB &&
        bytes[2] == 0xBF) {
      start = 3;
    }
    return utf8.decode(bytes.sublist(start), allowMalformed: true);
  }

  List<String> _splitCsvLines(String text) {
    final normalized = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    return normalized
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();
  }

  String _detectDelimiter(String headerLine) {
    final commaCount = ','.allMatches(headerLine).length;
    final semicolonCount = ';'.allMatches(headerLine).length;
    final tabCount = '\t'.allMatches(headerLine).length;
    if (tabCount > commaCount && tabCount > semicolonCount) {
      return '\t';
    }
    if (semicolonCount > commaCount) {
      return ';';
    }
    return ',';
  }

  List<String?> _parseCsvLine(String line, String delimiter) {
    final values = <String?>[];
    final buffer = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
        continue;
      }

      if (!inQuotes && char == delimiter) {
        values.add(buffer.toString());
        buffer.clear();
        continue;
      }

      buffer.write(char);
    }
    values.add(buffer.toString());
    return values;
  }

  String _csvEscape(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains(';')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}
