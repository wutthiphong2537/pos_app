import 'package:injectable/injectable.dart';

import 'domain/entities/app_config.dart';

@Singleton(as: AppConfig, env: [Environment.prod])
class PrdConfig implements AppConfig {
  @override
  String get baseUrl => 'https://api.dohome.pos';

  @override
  String get environmentName => 'prd';

  @override
  String get storeId => 'default';
}
