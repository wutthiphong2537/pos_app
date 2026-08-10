import 'package:injectable/injectable.dart';

import 'domain/entities/app_config.dart';

@Singleton(as: AppConfig, env: ['stg'])
class StgConfig implements AppConfig {
  @override
  String get baseUrl => 'https://api-stg.dohome.pos';

  @override
  String get environmentName => 'stg';

  @override
  String get storeId => 'default';
}
