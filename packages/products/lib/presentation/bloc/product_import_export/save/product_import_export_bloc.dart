import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../domain/entities/exported_excel_file.dart';
import '../../../../domain/entities/product_import_result.dart';
import '../../../../domain/repositories/product_excel_repository.dart';
import '../../../../domain/usecases/export_import_errors_usecase.dart';
import '../../../../domain/usecases/export_product_template_usecase.dart';
import '../../../../domain/usecases/export_products_usecase.dart';
import '../../../../domain/usecases/import_products_usecase.dart';
import '../../../../domain/usecases/preview_product_import_usecase.dart';
import 'product_import_export_event.dart';
import 'product_import_export_state.dart';

@injectable
class ProductImportExportBloc
    extends Bloc<ProductImportExportEvent, ProductImportExportState> {
  ProductImportExportBloc(
    this._exportProductsUseCase,
    this._exportTemplateUseCase,
    this._previewImportUseCase,
    this._importProductsUseCase,
    this._exportImportErrorsUseCase,
  ) : super(const ProductImportExportInitial()) {
    on<ProductExportRequested>(_onExportRequested);
    on<ProductTemplateExportRequested>(_onTemplateExportRequested);
    on<ProductImportPreviewRequested>(_onImportPreviewRequested);
    on<ProductImportConfirmed>(_onImportConfirmed);
    on<ProductImportExportReset>(_onReset);
  }

  final ExportProductsUseCase _exportProductsUseCase;
  final ExportProductTemplateUseCase _exportTemplateUseCase;
  final PreviewProductImportUseCase _previewImportUseCase;
  final ImportProductsUseCase _importProductsUseCase;
  final ExportImportErrorsUseCase _exportImportErrorsUseCase;

  Future<void> _onExportRequested(
    ProductExportRequested event,
    Emitter<ProductImportExportState> emit,
  ) async {
    emit(const ProductImportExportLoading());
    final result = await _exportProductsUseCase.execute(
      ExportProductsParams(
        categoryId: event.categoryId,
        includeInactive: event.includeInactive,
        columns: event.columns,
      ),
    );
    await result.when(
      success: (file) => emit(ProductExportReady(file)),
      failure: (error) => emit(ProductImportExportFailure(error.message)),
    );
  }

  Future<void> _onTemplateExportRequested(
    ProductTemplateExportRequested event,
    Emitter<ProductImportExportState> emit,
  ) async {
    emit(const ProductImportExportLoading());
    final result = await _exportTemplateUseCase.execute(const NoParams());
    await result.when(
      success: (file) => emit(ProductExportReady(file)),
      failure: (error) => emit(ProductImportExportFailure(error.message)),
    );
  }

  Future<void> _onImportPreviewRequested(
    ProductImportPreviewRequested event,
    Emitter<ProductImportExportState> emit,
  ) async {
    emit(const ProductImportExportLoading());
    final result = await _previewImportUseCase.execute(
      PreviewProductImportParams(
        filePath: event.filePath,
        mode: event.mode,
      ),
    );
    await result.when(
      success: (preview) => emit(
        ProductImportPreviewReady(
          preview: preview,
          filePath: event.filePath,
        ),
      ),
      failure: (error) => emit(ProductImportExportFailure(error.message)),
    );
  }

  Future<void> _onImportConfirmed(
    ProductImportConfirmed event,
    Emitter<ProductImportExportState> emit,
  ) async {
    emit(const ProductImportExportLoading());
    final result = await _importProductsUseCase.execute(
      ImportProductsParams(
        filePath: event.filePath,
        mode: event.mode,
      ),
    );

    ProductImportResult? importResult;
    await result.when(
      success: (data) async {
        importResult = data;
      },
      failure: (error) async {
        emit(ProductImportExportFailure(error.message));
      },
    );
    if (importResult == null) {
      return;
    }

    ExportedExcelFile? errorLogFile;
    if (importResult!.errors.isNotEmpty) {
      final errorResult = await _exportImportErrorsUseCase.execute(
        ExportImportErrorsParams(
          sourceFilePath: event.filePath,
          errors: importResult!.errors,
        ),
      );
      await errorResult.when(
        success: (file) async {
          errorLogFile = file;
        },
        failure: (_) async {},
      );
    }

    emit(
      ProductImportSuccess(
        result: importResult!,
        errorLogFile: errorLogFile,
      ),
    );
  }

  void _onReset(
    ProductImportExportReset event,
    Emitter<ProductImportExportState> emit,
  ) {
    emit(const ProductImportExportInitial());
  }
}
