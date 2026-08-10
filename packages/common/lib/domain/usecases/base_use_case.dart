import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/exceptions/api_exception.dart';

/// Marker for use cases that take no input parameters.
final class NoParams {
  const NoParams();
}

/// Discriminated result of [BaseUseCase.execute].
sealed class UseCaseResult<T> {
  const UseCaseResult();

  bool get isSuccess => this is UseCaseSuccess<T>;
  bool get isFailure => this is UseCaseFailure<T>;
}

final class UseCaseSuccess<T> extends UseCaseResult<T> {
  const UseCaseSuccess(this.value);

  final T value;
}

final class UseCaseFailure<T> extends UseCaseResult<T> {
  const UseCaseFailure(this.error);

  final ApiException error;
}

/// Shared execution wrapper for domain use cases.
abstract class BaseUseCase<P, R> {
  @protected
  Future<R> call(P params);

  Future<UseCaseResult<R>> execute(P params) async {
    try {
      return UseCaseSuccess(await call(params));
    } on ApiException catch (error) {
      return UseCaseFailure(error);
    } catch (error, stackTrace) {
      return UseCaseFailure(mapUnknownError(error, stackTrace));
    }
  }

  Stream<UseCaseResult<R>> stream(P params) async* {
    yield await execute(params);
  }

  @protected
  ApiException mapUnknownError(Object error, StackTrace stackTrace) {
    return UnknownException(
      message: error.toString(),
      details: stackTrace,
    );
  }
}

extension UseCaseResultX<T> on UseCaseResult<T> {
  T get valueOrThrow => switch (this) {
        UseCaseSuccess(:final value) => value,
        UseCaseFailure(:final error) => throw error,
      };

  ApiException get errorOrThrow => switch (this) {
        UseCaseFailure(:final error) => error,
        UseCaseSuccess() => throw StateError('Result is success'),
      };

  Future<void> when({
    FutureOr<void> Function(T value)? success,
    FutureOr<void> Function(ApiException error)? failure,
  }) async {
    switch (this) {
      case UseCaseSuccess(:final value):
        await success?.call(value);
      case UseCaseFailure(:final error):
        await failure?.call(error);
    }
  }

  UseCaseResult<U> map<U>(U Function(T value) transform) => switch (this) {
        UseCaseSuccess(:final value) => UseCaseSuccess(transform(value)),
        UseCaseFailure(:final error) => UseCaseFailure(error),
      };
}
