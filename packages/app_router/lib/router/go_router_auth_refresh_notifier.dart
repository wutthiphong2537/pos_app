import 'dart:async';

import 'package:app_event_bus/app_event_bus.dart';
import 'package:flutter/foundation.dart';

class GoRouterAuthRefreshNotifier extends ChangeNotifier {
  GoRouterAuthRefreshNotifier(AppEventBus eventBus) {
    _subscriptions.addAll([
      eventBus.listen<UserLoggedIn>((_) => notifyListeners()),
      eventBus.listen<SessionCleared>((_) => notifyListeners()),
    ]);
  }

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    super.dispose();
  }
}
