import 'package:injectable/injectable.dart';

import '../entities/store_settings.dart';
import '../repositories/store_settings_repository.dart';

@injectable
class GetStoreSettingsUseCase {
  GetStoreSettingsUseCase(this._repository);

  final StoreSettingsRepository _repository;

  Future<StoreSettings> call() => _repository.getStoreSettings();
}

@injectable
class SaveStoreSettingsUseCase {
  SaveStoreSettingsUseCase(this._repository);

  final StoreSettingsRepository _repository;

  Future<void> call(StoreSettings settings) =>
      _repository.saveStoreSettings(settings);
}
