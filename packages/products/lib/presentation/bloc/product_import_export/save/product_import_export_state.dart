import 'package:equatable/equatable.dart';

import '../../../../domain/entities/exported_excel_file.dart';
import '../../../../domain/entities/product_import_preview.dart';
import '../../../../domain/entities/product_import_result.dart';

sealed class ProductImportExportState extends Equatable {
  const ProductImportExportState();

  @override
  List<Object?> get props => [];
}

final class ProductImportExportInitial extends ProductImportExportState {
  const ProductImportExportInitial();
}

final class ProductImportExportLoading extends ProductImportExportState {
  const ProductImportExportLoading();
}

final class ProductExportReady extends ProductImportExportState {
  const ProductExportReady(this.file);

  final ExportedExcelFile file;

  @override
  List<Object?> get props => [file];
}

final class ProductImportPreviewReady extends ProductImportExportState {
  const ProductImportPreviewReady({
    required this.preview,
    required this.filePath,
  });

  final ProductImportPreview preview;
  final String filePath;

  @override
  List<Object?> get props => [preview, filePath];
}

final class ProductImportSuccess extends ProductImportExportState {
  const ProductImportSuccess({
    required this.result,
    this.errorLogFile,
  });

  final ProductImportResult result;
  final ExportedExcelFile? errorLogFile;

  @override
  List<Object?> get props => [result, errorLogFile];
}

final class ProductImportExportFailure extends ProductImportExportState {
  const ProductImportExportFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
