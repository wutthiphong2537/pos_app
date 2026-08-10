import 'package:app_event_bus/app_event_bus.dart';
import 'package:injectable/injectable.dart';

import '../repositories/staff_session_repository.dart';

@injectable
class ClearSessionUseCase {
  ClearSessionUseCase(
    this._eventBus,
    this._staffSessionRepository,
  );

  final AppEventBus _eventBus;
  final StaffSessionRepository _staffSessionRepository;

  Future<void> call({SessionClearReason reason = SessionClearReason.unknown}) async {
    await _staffSessionRepository.clearSession();
    _eventBus.fire(SessionCleared(reason: reason));
  }
}
