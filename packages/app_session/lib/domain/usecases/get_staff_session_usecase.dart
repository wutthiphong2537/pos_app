import 'package:injectable/injectable.dart';

import '../entities/staff_session.dart';
import '../repositories/staff_session_repository.dart';

@injectable
class GetStaffSessionUseCase {
  GetStaffSessionUseCase(this._repository);

  final StaffSessionRepository _repository;

  Future<StaffSession?> call() => _repository.getSession();
}
