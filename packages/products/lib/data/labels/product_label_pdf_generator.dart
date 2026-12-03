import 'dart:typed_data';

import 'package:barcode/barcode.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/product_entity.dart';

class ProductLabelItem {
  const ProductLabelItem({
    required this.name,
    required this.price,
    this.barcode,
    this.sku,
    this.unit = '',
  });

  factory ProductLabelItem.fromProduct(ProductEntity product) {
    return ProductLabelItem(
      name: product.name,
      price: product.price,
      barcode: product.barcode,
      sku: product.sku,
      unit: product.unit,
    );
  }

  final String name;
  final double price;
  final String? barcode;
  final String? sku;
  final String unit;
}

@injectable
class ProductLabelPdfGenerator {
  Future<Uint8List> generatePriceTags({
    required List<ProductLabelItem> items,
    required PriceTagLayout layout,
    required StoreSettings store,
  }) {
    return _generate(
      items: items,
      columns: layout.gridColumns,
      rows: layout.gridRows,
      builder: (item) => _priceCard(item, layout, store),
    );
  }

  Future<Uint8List> generateShelfTags({
    required List<ProductLabelItem> items,
    required ShelfTagLayout layout,
    required StoreSettings store,
  }) {
    return _generate(
      items: items,
      columns: layout.gridColumns,
      rows: layout.gridRows,
      builder: (item) => _shelfCard(item, layout, store),
    );
  }

  Future<Uint8List> _generate({
    required List<ProductLabelItem> items,
    required int columns,
    required int rows,
    required pw.Widget Function(ProductLabelItem item) builder,
  }) async {
    final doc = pw.Document();
    final perPage = (columns * rows).clamp(1, 40);
    for (var index = 0; index < items.length; index += perPage) {
      final pageItems = items.sublist(
        index,
        index + perPage > items.length ? items.length : index + perPage,
      );
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16),
          build: (context) => pw.GridView(
            crossAxisCount: columns,
            childAspectRatio: columns >= 3 ? 1.4 : 1.2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: pageItems.map(builder).toList(),
          ),
        ),
      );
    }
    return doc.save();
  }

  pw.Widget _priceCard(
    ProductLabelItem item,
    PriceTagLayout layout,
    StoreSettings store,
  ) {
    final code = (item.barcode?.isNotEmpty ?? false)
        ? item.barcode!
        : (item.sku ?? '');
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey700),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          if (layout.showStoreName)
            pw.Text(
              store.storeName,
              style: const pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.center,
            ),
          if (layout.showName)
            pw.Text(
              item.name,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
              ),
              textAlign: pw.TextAlign.center,
              maxLines: 2,
            ),
          if (layout.showSku && (item.sku?.isNotEmpty ?? false))
            pw.Text('SKU: ${item.sku}', style: const pw.TextStyle(fontSize: 8)),
          if (layout.showPrice)
            pw.Text(
              '${item.price.toStringAsFixed(2)} ฿',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          if (layout.showUnit && item.unit.isNotEmpty)
            pw.Text('/ ${item.unit}', style: const pw.TextStyle(fontSize: 8)),
          if (layout.showBarcode && code.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.BarcodeWidget(
              barcode: Barcode.code128(),
              data: code,
              width: 90,
              height: 28,
              drawText: true,
            ),
          ],
        ],
      ),
    );
  }

  pw.Widget _shelfCard(
    ProductLabelItem item,
    ShelfTagLayout layout,
    StoreSettings store,
  ) {
    final code = (item.barcode?.isNotEmpty ?? false)
        ? item.barcode!
        : (item.sku ?? '');
    final priceSize = layout.largePrice ? 22.0 : 14.0;
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey800, width: 1.5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Text(
            store.storeName,
            style: const pw.TextStyle(fontSize: 9),
          ),
          if (layout.showName)
            pw.Text(
              item.name,
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
              textAlign: pw.TextAlign.center,
              maxLines: 2,
            ),
          if (layout.showPrice)
            pw.Text(
              '${item.price.toStringAsFixed(2)} ฿',
              style: pw.TextStyle(
                fontSize: priceSize,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          if (layout.showSku && (item.sku?.isNotEmpty ?? false))
            pw.Text('SKU: ${item.sku}', style: const pw.TextStyle(fontSize: 8)),
          if (layout.showBarcode && code.isNotEmpty) ...[
            pw.SizedBox(height: 6),
            pw.BarcodeWidget(
              barcode: Barcode.code128(),
              data: code,
              width: 120,
              height: 36,
              drawText: true,
            ),
          ],
        ],
      ),
    );
  }
}
