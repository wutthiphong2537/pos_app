// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_database/app_database.dart' as _i524;
import 'package:injectable/injectable.dart' as _i526;
import 'package:reports/data/repositories/report_repository_impl.dart' as _i214;
import 'package:reports/domain/repositories/report_repository.dart' as _i968;
import 'package:reports/domain/usecases/get_reports_usecases.dart' as _i909;
import 'package:reports/presentation/bloc/reports/reports_bloc.dart' as _i844;

class ReportsPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i968.ReportRepository>(
        () => _i214.ReportRepositoryImpl(gh<_i524.SaleDao>()));
    gh.factory<_i909.GetDailySalesReportUseCase>(
        () => _i909.GetDailySalesReportUseCase(gh<_i968.ReportRepository>()));
    gh.factory<_i909.GetTopProductsReportUseCase>(
        () => _i909.GetTopProductsReportUseCase(gh<_i968.ReportRepository>()));
    gh.factory<_i844.ReportsBloc>(() => _i844.ReportsBloc(
          gh<_i909.GetDailySalesReportUseCase>(),
          gh<_i909.GetTopProductsReportUseCase>(),
        ));
  }
}
