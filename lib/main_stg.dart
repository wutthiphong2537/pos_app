import 'package:app_di/app_di.dart';
import 'package:flutter/material.dart';

import 'app.dart' show App;
import 'flavors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  F.appFlavor = Flavor.stg;

  await FirebaseInitializer.initialize();
  await configureDependencies('stg');
  await getIt<SyncService>().start();

  runApp(const App());
}
