import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:printing/printing.dart';

import '../../data/labels/product_label_pdf_generator.dart';
import '../entities/product_entity.dart';

enum ProductLabelKind { priceTag, shelfTag }

@injectable
class PrintProductLabelsUseCase {
  PrintProductLabelsUseCase(
    this._pdf,
    this._printProfiles,
    this._storeSettings,
  );

  final ProductLabelPdfGenerator _pdf;
  final PrintProfileRepository _printProfiles;
  final StoreSettingsRepository _storeSettings;

  Future<void> call({
    required List<ProductEntity> products,
    required ProductLabelKind kind,
  }) async {
    if (products.isEmpty) {
      throw StateError('ไม่มีสินค้าที่จะพิมพ์ป้าย');
    }
    final store = await _storeSettings.getStoreSettings();
    final items =
        products.map(ProductLabelItem.fromProduct).toList(growable: false);
    final bytes = switch (kind) {
      ProductLabelKind.priceTag => await _pdf.generatePriceTags(
          items: items,
          layout: (await _printProfiles.getActiveProfile(
            PrintDocumentKind.priceTag,
          ))
                  .priceTagLayout ??
              PriceTagLayout.defaults(),
          store: store,
        ),
      ProductLabelKind.shelfTag => await _pdf.generateShelfTags(
          items: items,
          layout: (await _printProfiles.getActiveProfile(
            PrintDocumentKind.shelfTag,
          ))
                  .shelfTagLayout ??
              ShelfTagLayout.defaults(),
          store: store,
        ),
    };
    final filename = kind == ProductLabelKind.priceTag
        ? 'price-tags.pdf'
        : 'shelf-tags.pdf';
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }
}
