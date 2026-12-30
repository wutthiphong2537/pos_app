// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _i687;

import 'package:app_config/app_config.dart' as _i651;
import 'package:app_database/app_database.dart' as _i524;
import 'package:app_sync/app_sync.dart' as _i453;
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:customers/data/datasources/member_remote_datasource.dart'
    as _i736;
import 'package:customers/data/repositories/member_repository_impl.dart'
    as _i701;
import 'package:customers/domain/repositories/member_repository.dart' as _i636;
import 'package:customers/domain/usecases/member_usecases.dart' as _i467;
import 'package:customers/presentation/bloc/member_form/form/member_form_bloc.dart'
    as _i328;
import 'package:customers/presentation/bloc/member_save/save/member_save_bloc.dart'
    as _i706;
import 'package:customers/presentation/bloc/members/members_bloc.dart' as _i988;
import 'package:injectable/injectable.dart' as _i526;

class CustomersPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.factory<_i328.MemberFormBloc>(() => _i328.MemberFormBloc());
    gh.lazySingleton<_i736.MemberRemoteDataSource>(
      () => _i736.MemberRemoteDataSource(
        gh<_i974.FirebaseFirestore>(),
        gh<_i651.AppConfig>(),
      ),
    );
    gh.lazySingleton<_i636.MemberRepository>(
      () => _i701.MemberRepositoryImpl(
        gh<_i524.CustomerDao>(),
        gh<_i524.SaleDao>(),
        gh<_i524.LaundryDao>(),
        gh<_i524.SyncOutboxDao>(),
        gh<_i736.MemberRemoteDataSource>(),
        gh<_i453.LaundryCloudService>(),
        gh<_i453.SyncService>(),
      ),
    );
    gh.factory<_i467.SearchMembersUseCase>(
      () => _i467.SearchMembersUseCase(gh<_i636.MemberRepository>()),
    );
    gh.factory<_i467.LoadMemberDashboardUseCase>(
      () => _i467.LoadMemberDashboardUseCase(gh<_i636.MemberRepository>()),
    );
    gh.factory<_i467.SaveMemberUseCase>(
      () => _i467.SaveMemberUseCase(gh<_i636.MemberRepository>()),
    );
    gh.factory<_i467.SetMemberActiveUseCase>(
      () => _i467.SetMemberActiveUseCase(gh<_i636.MemberRepository>()),
    );
    gh.factory<_i706.MemberSaveBloc>(
      () => _i706.MemberSaveBloc(
        gh<_i467.SaveMemberUseCase>(),
        gh<_i467.SetMemberActiveUseCase>(),
      ),
    );
    gh.factory<_i988.MembersBloc>(
      () => _i988.MembersBloc(
        gh<_i467.SearchMembersUseCase>(),
        gh<_i467.LoadMemberDashboardUseCase>(),
      ),
    );
  }
}
