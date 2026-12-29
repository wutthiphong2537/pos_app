import 'dart:io';
import 'dart:typed_data';

import 'package:common/common.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/exported_excel_file.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/product_import_mode.dart';
import '../../domain/entities/product_import_preview.dart';
import '../../domain/entities/product_import_result.dart';
import '../../domain/entities/product_import_row.dart';
import '../../domain/repositories/product_excel_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product/product_local_datasource.dart';
import '../excel/product_excel_codec.dart';

@LazySingleton(as: ProductExcelRepository)
class ProductExcelRepositoryImpl implements ProductExcelRepository {
  ProductExcelRepositoryImpl(
    this._codec,
    this._productRepository,
    this._localDataSource,
  );

  final ProductExcelCodec _codec;
  final ProductRepository _productRepository;
  final ProductLocalDataSource _localDataSource;
  final Uuid _uuid = const Uuid();

  @override
  Future<ExportedExcelFile> exportProducts(ExportProductsParams params) async {
    final products = await _productRepository.getProductsForExport(
      categoryId: params.categoryId,
      includeInactive: params.includeInactive,
    );
    final bytes = _codec.writeProducts(
      products,
      columns: params.columns,
    );
    return _writeTempFile(
      bytes: bytes,
      prefix: 'products',
      extension: 'xlsx',
    );
  }

  @override
  Future<ExportedExcelFile> exportTemplate() async {
    final bytes = _codec.writeTemplate();
    return _writeTempFile(
      bytes: bytes,
      prefix: 'products_template',
      extension: 'xlsx',
    );
  }

  @override
  Future<ProductImportPreview> previewImport(
    String filePath,
    ProductImportMode mode,
  ) async {
    final rows = await _readRows(filePath);
    final previews = await _buildPreviews(rows, mode);
    return ProductImportPreview(rows: previews, mode: mode);
  }

  @override
  Future<ProductImportResult> importProducts(
    String filePath,
    ProductImportMode mode,
  ) async {
    final previews = await previewImport(filePath, mode);
    var created = 0;
    var updated = 0;
    var skipped = 0;
    var failed = 0;
    final errors = <ProductImportRowError>[];

    for (final preview in previews.rows) {
      if (preview.hasError) {
        skipped++;
        errors.add(
          ProductImportRowError(
            rowNumber: preview.row.rowNumber,
            message: preview.error!,
          ),
        );
        continue;
      }

      try {
        final action = await _applyRow(preview.row, mode);
        switch (action) {
          case ProductImportPreviewAction.create:
            created++;
          case ProductImportPreviewAction.update:
            updated++;
          case ProductImportPreviewAction.skip:
            skipped++;
        }
      } on UnknownException catch (error) {
        failed++;
        errors.add(
          ProductImportRowError(
            rowNumber: preview.row.rowNumber,
            message: error.message,
          ),
        );
      }
    }

    return ProductImportResult(
      created: created,
      updated: updated,
      skipped: skipped,
      failed: failed,
      errors: errors,
    );
  }

  @override
  Future<ExportedExcelFile> exportImportErrors({
    required String sourceFilePath,
    required List<ProductImportRowError> errors,
  }) async {
    if (errors.isEmpty) {
      throw const UnknownException(message: 'ไม่มีแถวที่ล้มเหลว');
    }

    final rows = await _readRows(sourceFilePath);
    final rowsByNumber = {for (final row in rows) row.rowNumber: row};
    final payload = errors
        .map(
          (error) => (
            rowNumber: error.rowNumber,
            row: rowsByNumber[error.rowNumber],
            message: error.message,
          ),
        )
        .toList();
    final bytes = _codec.writeImportErrors(payload);
    return _writeTempFile(
      bytes: bytes,
      prefix: 'import_errors',
      extension: 'xlsx',
    );
  }

  Future<List<ProductImportRow>> _readRows(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw const UnknownException(message: 'ไม่พบไฟล์ที่เลือก');
    }

    final length = await file.length();
    if (length > 5 * 1024 * 1024) {
      throw const UnknownException(message: 'ไฟล์ใหญ่เกิน 5 MB');
    }

    final bytes = await file.readAsBytes();
    try {
      return _codec.parseRows(
        Uint8List.fromList(bytes),
        fileName: filePath,
      );
    } on FormatException catch (error) {
      throw UnknownException(message: error.message);
    }
  }

  Future<List<ProductImportRowPreview>> _buildPreviews(
    List<ProductImportRow> rows,
    ProductImportMode mode,
  ) async {
    final barcodeRows = <String, int>{};
    final skuRows = <String, int>{};
    final previews = <ProductImportRowPreview>[];

    for (final row in rows) {
      final validationError = _validateRow(row);
      if (validationError != null) {
        previews.add(ProductImportRowPreview(row: row, error: validationError));
        continue;
      }

      final barcode = row.barcode?.trim();
      final sku = row.sku?.trim();

      if (barcode != null && barcode.isNotEmpty) {
        final duplicateRow = barcodeRows[barcode.toLowerCase()];
        if (duplicateRow != null) {
          previews.add(
            ProductImportRowPreview(
              row: row,
              error: 'บาร์โค้ดซ้ำในไฟล์ (แถว $duplicateRow)',
            ),
          );
          continue;
        }
        barcodeRows[barcode.toLowerCase()] = row.rowNumber;
      }

      if (sku != null && sku.isNotEmpty) {
        final duplicateRow = skuRows[sku.toLowerCase()];
        if (duplicateRow != null) {
          previews.add(
            ProductImportRowPreview(
              row: row,
              error: 'SKU ซ้ำในไฟล์ (แถว $duplicateRow)',
            ),
          );
          continue;
        }
        skuRows[sku.toLowerCase()] = row.rowNumber;
      }

      final existing = await _findExisting(barcode: barcode, sku: sku);
      final plannedAction = _plannedAction(mode: mode, existing: existing);
      if (plannedAction == null) {
        previews.add(
          ProductImportRowPreview(
            row: row,
            error: switch (mode) {
              ProductImportMode.addOnly =>
                'มีสินค้านี้ในระบบแล้ว (โหมดเพิ่มใหม่)',
              ProductImportMode.updateOnly =>
                'ไม่พบสินค้าในระบบ (โหมดอัปเดต)',
              ProductImportMode.upsert => 'ไม่สามารถนำเข้าแถวนี้ได้',
            },
          ),
        );
        continue;
      }

      previews.add(
        ProductImportRowPreview(
          row: row,
          plannedAction: plannedAction,
        ),
      );
    }

    return previews;
  }

  String? _validateRow(ProductImportRow row) {
    final name = row.name?.trim();
    if (name == null || name.isEmpty) {
      return 'กรุณาระบุชื่อสินค้า';
    }

    final barcode = row.barcode?.trim();
    final sku = row.sku?.trim();
    if ((barcode == null || barcode.isEmpty) && (sku == null || sku.isEmpty)) {
      return 'ต้องระบุบาร์โค้ดหรือ SKU อย่างน้อย 1 รายการ';
    }

    if (row.price == null) {
      return 'กรุณาระบุราคาขาย';
    }
    if (row.price! < 0) {
      return 'ราคาต้องไม่ต่ำกว่า 0';
    }
    if (row.cost != null && row.cost! < 0) {
      return 'ต้นทุนต้องไม่ต่ำกว่า 0';
    }
    if (row.stock != null && row.stock! < 0) {
      return 'สต็อกต้องไม่ต่ำกว่า 0';
    }

    return null;
  }

  ProductImportPreviewAction? _plannedAction({
    required ProductImportMode mode,
    required ProductEntity? existing,
  }) {
    return switch (mode) {
      ProductImportMode.addOnly when existing == null =>
        ProductImportPreviewAction.create,
      ProductImportMode.addOnly => null,
      ProductImportMode.updateOnly when existing != null =>
        ProductImportPreviewAction.update,
      ProductImportMode.updateOnly => null,
      ProductImportMode.upsert when existing == null =>
        ProductImportPreviewAction.create,
      ProductImportMode.upsert => ProductImportPreviewAction.update,
    };
  }

  Future<ProductEntity?> _findExisting({String? barcode, String? sku}) async {
    if (barcode != null && barcode.isNotEmpty) {
      final product = await _localDataSource.findAnyByBarcode(barcode);
      if (product != null) {
        return product;
      }
    }

    if (sku != null && sku.isNotEmpty) {
      return _localDataSource.findAnyBySku(sku);
    }

    return null;
  }

  Future<ProductImportPreviewAction> _applyRow(
    ProductImportRow row,
    ProductImportMode mode,
  ) async {
    final barcode = row.barcode?.trim();
    final sku = row.sku?.trim();
    final existing = await _findExisting(barcode: barcode, sku: sku);
    final action = _plannedAction(mode: mode, existing: existing);
    if (action == null) {
      throw UnknownException(
        message: switch (mode) {
          ProductImportMode.addOnly => 'มีสินค้านี้ในระบบแล้ว',
          ProductImportMode.updateOnly => 'ไม่พบสินค้าในระบบ',
          ProductImportMode.upsert => 'ไม่สามารถนำเข้าแถวนี้ได้',
        },
      );
    }

    final now = DateTime.now();
    final categoryName = row.category?.trim();
    final categoryId = categoryName == null || categoryName.isEmpty
        ? existing?.categoryId
        : await _productRepository.resolveCategoryId(categoryName);

    final product = ProductEntity(
      id: existing?.id ?? _uuid.v4(),
      barcode: barcode ?? existing?.barcode,
      sku: sku ?? existing?.sku,
      name: row.name!.trim(),
      categoryId: categoryId,
      categoryName: categoryName ?? existing?.categoryName,
      unit: row.unit?.trim().isNotEmpty == true
          ? row.unit!.trim()
          : (existing?.unit ?? 'ชิ้น'),
      price: row.price ?? existing?.price ?? 0,
      cost: row.cost ?? existing?.cost,
      stock: row.stock ?? existing?.stock ?? 0,
      isActive: row.isActive ?? existing?.isActive ?? true,
      isQuickKey: existing?.isQuickKey ?? false,
      isVatable: existing?.isVatable ?? true,
      earnsPoints: existing?.earnsPoints ?? true,
      tracksExpiry: row.tracksExpiry ?? existing?.tracksExpiry ?? false,
      expiryAlertDays: row.expiryAlertDays ?? existing?.expiryAlertDays,
      defaultShelfLifeDays:
          row.defaultShelfLifeDays ?? existing?.defaultShelfLifeDays,
      imageLocalPath: existing?.imageLocalPath,
      imageStoragePath: existing?.imageStoragePath,
      imageUrl: existing?.imageUrl,
      imageUpdatedAt: existing?.imageUpdatedAt,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    await _productRepository.saveProduct(product);
    return action;
  }

  Future<ExportedExcelFile> _writeTempFile({
    required Uint8List bytes,
    required String prefix,
    required String extension,
  }) async {
    final directory = await getTemporaryDirectory();
    final timestamp = _timestamp();
    final fileName = '${prefix}_$timestamp.$extension';
    final filePath = p.join(directory.path, fileName);
    await File(filePath).writeAsBytes(bytes, flush: true);
    return ExportedExcelFile(filePath: filePath, fileName: fileName);
  }

  String _timestamp() {
    final now = DateTime.now();
    final year = now.year.toString().padLeft(4, '0');
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$year$month${day}_$hour$minute';
  }
}
