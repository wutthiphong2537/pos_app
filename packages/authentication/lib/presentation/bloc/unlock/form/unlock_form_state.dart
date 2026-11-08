import 'package:equatable/equatable.dart';

sealed class UnlockFormState extends Equatable {
  const UnlockFormState();

  @override
  List<Object?> get props => [];
}

final class UnlockFormReady extends UnlockFormState {
  const UnlockFormReady({this.pin = '', this.maxLength = 4});

  final String pin;
  final int maxLength;

  bool get isComplete => pin.length == maxLength;

  String get maskedPin => List.filled(pin.length, '•').join();

  UnlockFormReady copyWith({String? pin, int? maxLength}) {
    return UnlockFormReady(
      pin: pin ?? this.pin,
      maxLength: maxLength ?? this.maxLength,
    );
  }

  @override
  List<Object?> get props => [pin, maxLength];
}
