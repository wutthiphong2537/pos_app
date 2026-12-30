import 'package:app_database/app_database.dart';
import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../domain/entities/shelf_label_print.dart';
import '../../domain/repositories/shelf_label_print_repository.dart';
import '../labels/shelf_label_pdf_generator.dart';

@LazySingleton(as: ShelfLabelPrintRepository)
class ShelfLabelPrintRepositoryImpl implements ShelfLabelPrintRepository {
  ShelfLabelPrintRepositoryImpl(
    this._settings,
    this._store,
    this._locations,
    this._categories,
    this._promotions,
    this._pdf,
  );

  final ShelfLabelRepository _settings;
  final StoreSettingsRepository _store;
  final StorageLocationDao _locations;
  final CategoryDao _categories;
  final PromotionDao _promotions;
  final ShelfLabelPdfGenerator _pdf;

  @override
  Future<ShelfLabelPrintContext> loadContext() async {
    final settings = await _settings.getSettings();
    final store = await _store.getStoreSettings();
    final locations = await _locations.getAll();
    final categories = await _categories.getAll();
    final promotions = await _promotions.getAll();
    return ShelfLabelPrintContext(
      settings: settings,
      storeName: store.storeName,
      printedAt: DateTime.now(),
      locations: {
        for (final l in locations)
          l.id: [
            l.code.trim(),
            l.name.trim(),
          ].where((s) => s.isNotEmpty).join(' '),
      },
      categories: {for (final c in categories) c.id: c.name},
      promos: [
        for (final p in promotions)
          if (p.isActive &&
              p.kind == 'group_price' &&
              shelfLabelGroupLabels.containsKey(p.customerGroup))
            ShelfLabelPromoRule(
              name: p.name,
              group: p.customerGroup!,
              discountType: p.discountType,
              productId: p.productId,
              categoryId: p.categoryId,
              startsAt: p.startsAt,
              endsAt: p.endsAt,
              amountSatang: p.amountSatang,
              percent: p.percent,
              specialPriceSatang: p.specialPriceSatang,
            ),
      ],
    );
  }

  @override
  Future<void> output({
    required ShelfLabelLayout layout,
    required List<ShelfLabelPrintItem> items,
    required ShelfLabelOutput output,
  }) async {
    final bytes = await _pdf.generate(layout: layout, items: items);
    switch (output) {
      case ShelfLabelOutput.print:
        await Printing.layoutPdf(
          onLayout: (_) async => bytes,
          name: 'shelf-labels',
          format: PdfPageFormat.a4,
          dynamicLayout: false,
        );
      case ShelfLabelOutput.share:
        await Printing.sharePdf(bytes: bytes, filename: 'shelf-labels.pdf');
    }
  }
}
