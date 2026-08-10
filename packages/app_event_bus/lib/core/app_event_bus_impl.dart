import 'dart:async';

import 'package:injectable/injectable.dart';

import '../domain/app_event_bus.dart';
import '../events/app_event.dart';

@LazySingleton(as: AppEventBus)
class AppEventBusImpl implements AppEventBus {
  final StreamController<AppEvent> _controller =
      StreamController<AppEvent>.broadcast();

  @override
  void fire(AppEvent event) {
    if (_controller.isClosed) {
      throw StateError('AppEventBus is closed');
    }
    _controller.add(event);
  }

  @override
  Stream<T> on<T extends AppEvent>() {
    return _controller.stream.where((event) => event is T).cast<T>();
  }

  void dispose() {
    unawaited(_controller.close());
  }
}
