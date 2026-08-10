import 'dart:async';

import 'package:app_di/app_di.dart'
    show FirebaseInitializer, SyncService, configureDependencies, getIt;
import 'package:flutter/material.dart';

import 'app.dart' show App;

FutureOr<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const env = String.fromEnvironment('flavor', defaultValue: 'prd');

  await FirebaseInitializer.initialize();
  await configureDependencies(env);
  await getIt<SyncService>().start();

  runApp(const App());
}
