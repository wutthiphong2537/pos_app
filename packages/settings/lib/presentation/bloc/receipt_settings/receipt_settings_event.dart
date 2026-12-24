import 'package:common/common.dart';
import 'package:equatable/equatable.dart';

sealed class ReceiptSettingsEvent extends Equatable {
  const ReceiptSettingsEvent();

  @override
  List<Object?> get props => [];
}

final class ReceiptSettingsStarted extends ReceiptSettingsEvent {
  const ReceiptSettingsStarted();
}

final class ReceiptSettingsLayoutChanged extends ReceiptSettingsEvent {
  const ReceiptSettingsLayoutChanged(this.layout);

  final ReceiptLayout layout;

  @override
  List<Object?> get props => [layout];
}

final class ReceiptSettingsLabelChanged extends ReceiptSettingsEvent {
  const ReceiptSettingsLabelChanged({required this.key, required this.value});

  final String key;
  final String value;

  @override
  List<Object?> get props => [key, value];
}

final class ReceiptSettingsSaved extends ReceiptSettingsEvent {
  const ReceiptSettingsSaved();
}

final class ReceiptSettingsTestPrintRequested extends ReceiptSettingsEvent {
  const ReceiptSettingsTestPrintRequested();
}

final class ReceiptSettingsResetDefaults extends ReceiptSettingsEvent {
  const ReceiptSettingsResetDefaults();
}

final class ReceiptSettingsSyncFromFirebaseRequested
    extends ReceiptSettingsEvent {
  const ReceiptSettingsSyncFromFirebaseRequested();
}

final class ReceiptSettingsRemoteApplied extends ReceiptSettingsEvent {
  const ReceiptSettingsRemoteApplied();
}
