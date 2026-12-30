import 'package:injectable/injectable.dart';

import '../entities/shelf_label_layout.dart';
import '../repositories/shelf_label_repository.dart';

@injectable
class GetShelfLabelSettingsUseCase {
  GetShelfLabelSettingsUseCase(this._repository);

  final ShelfLabelRepository _repository;

  Future<ShelfLabelSettings> call() => _repository.getSettings();
}
