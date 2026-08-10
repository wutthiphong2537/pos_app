/// Base class for all application exceptions used by use cases.
abstract class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.details,
  });

  final String message;
  final int? statusCode;
  final dynamic details;

  @override
  String toString() => '$runtimeType: $message';
}

class UnknownException extends ApiException {
  const UnknownException({
    required super.message,
    super.statusCode,
    super.details,
  });
}
