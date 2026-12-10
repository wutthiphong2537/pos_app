import 'package:common/common.dart';
import 'package:injectable/injectable.dart';

import '../entities/money_service_order.dart';
import '../entities/money_service_settings.dart';
import '../repositories/money_service_repository.dart';

@injectable
class GetMoneyServiceSettingsUseCase {
  GetMoneyServiceSettingsUseCase(this._repository);

  final MoneyServiceRepository _repository;

  Future<MoneyServiceSettings> call({bool syncRemote = false}) =>
      _repository.getSettings(syncRemote: syncRemote);
}

class CreateMoneyServiceOrderParams {
  const CreateMoneyServiceOrderParams({
    required this.input,
  });

  final CreateMoneyServiceOrderInput input;
}

@injectable
class CreateMoneyServiceOrderUseCase
    extends BaseUseCase<CreateMoneyServiceOrderParams, MoneyServiceOrder> {
  CreateMoneyServiceOrderUseCase(this._repository);

  final MoneyServiceRepository _repository;

  @override
  Future<MoneyServiceOrder> call(CreateMoneyServiceOrderParams params) {
    return _repository.createOrder(params.input);
  }
}
