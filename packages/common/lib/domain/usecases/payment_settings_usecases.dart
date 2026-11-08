import 'package:injectable/injectable.dart';

import '../repositories/payment_settings_repository.dart';

@injectable
class GetPromptPayIdUseCase {
  GetPromptPayIdUseCase(this._repository);

  final PaymentSettingsRepository _repository;

  Future<String?> call() => _repository.getPromptPayId();
}

@injectable
class SavePromptPayIdUseCase {
  SavePromptPayIdUseCase(this._repository);

  final PaymentSettingsRepository _repository;

  Future<void> call(String? promptPayId) =>
      _repository.savePromptPayId(promptPayId);
}
