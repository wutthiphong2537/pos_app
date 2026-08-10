import 'package:injectable/injectable.dart';

import 'domain/entities/app_config.dart';

@Singleton(as: AppConfig, env: [Environment.dev])
class DevConfig implements AppConfig {
  @override
  String get baseUrl => 'https://api-dev.dohome.pos';

  @override
  String get environmentName => 'dev';

  @override
  String get storeId => 'default';
}
