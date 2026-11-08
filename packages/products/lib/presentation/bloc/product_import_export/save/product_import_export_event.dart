import 'package:equatable/equatable.dart';

import '../../../../domain/entities/product_export_column.dart';
import '../../../../domain/entities/product_import_mode.dart';

sealed class ProductImportExportEvent extends Equatable {
  const ProductImportExportEvent();

  @override
  List<Object?> get props => [];
}

final class ProductExportRequested extends ProductImportExportEvent {
  const ProductExportRequested({
    this.categoryId,
    this.includeInactive = true,
    this.columns = ProductExportColumn.defaults,
  });

  final String? categoryId;
  final bool includeInactive;
  final List<ProductExportColumn> columns;

  @override
  List<Object?> get props => [categoryId, includeInactive, columns];
}

final class ProductTemplateExportRequested extends ProductImportExportEvent {
  const ProductTemplateExportRequested();
}

final class ProductImportPreviewRequested extends ProductImportExportEvent {
  const ProductImportPreviewRequested({
    required this.filePath,
    this.mode = ProductImportMode.upsert,
  });

  final String filePath;
  final ProductImportMode mode;

  @override
  List<Object?> get props => [filePath, mode];
}

final class ProductImportConfirmed extends ProductImportExportEvent {
  const ProductImportConfirmed({
    required this.filePath,
    this.mode = ProductImportMode.upsert,
  });

  final String filePath;
  final ProductImportMode mode;

  @override
  List<Object?> get props => [filePath, mode];
}

final class ProductImportExportReset extends ProductImportExportEvent {
  const ProductImportExportReset();
}
