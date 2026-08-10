/// Base class for environment-specific configurations.
abstract class AppConfig {
  /// The base URL for the API endpoint.
  String get baseUrl;

  /// The environment name (e.g., 'dev', 'stg', 'prd').
  String get environmentName;

  /// Store / branch id for Firebase paths (`stores/{storeId}/…`).
  String get storeId;
}
