import 'app_event.dart';

enum SessionClearReason {
  logout,
  expired,
  unknown,
}

final class UserLoggedIn extends AppEvent {
  const UserLoggedIn();
}

final class SessionCleared extends AppEvent {
  const SessionCleared({this.reason = SessionClearReason.unknown});

  final SessionClearReason reason;
}
