import 'dart:async';

import '../events/app_event.dart';

abstract interface class AppEventBus {
  void fire(AppEvent event);

  Stream<T> on<T extends AppEvent>();
}

extension AppEventBusListen on AppEventBus {
  StreamSubscription<T> listen<T extends AppEvent>(
    void Function(T event) onEvent, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) =>
      on<T>().listen(
        onEvent,
        onError: onError,
        onDone: onDone,
        cancelOnError: cancelOnError,
      );
}
