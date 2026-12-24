import 'package:equatable/equatable.dart';

sealed class ReceiptSettingsEvent extends Equatable {
  const ReceiptSettingsEvent();

  @override
  List<Object?> get props => [];
}

final class ReceiptSettingsStarted extends ReceiptSettingsEvent {
  const ReceiptSettingsStarted();
}

final class ReceiptSettingsRemoteApplied extends ReceiptSettingsEvent {
  const ReceiptSettingsRemoteApplied();
}
