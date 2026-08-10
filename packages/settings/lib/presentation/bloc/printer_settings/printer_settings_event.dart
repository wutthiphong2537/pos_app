import 'package:equatable/equatable.dart';

sealed class PrinterSettingsEvent extends Equatable {
  const PrinterSettingsEvent();

  @override
  List<Object?> get props => [];
}

final class PrinterSettingsStarted extends PrinterSettingsEvent {
  const PrinterSettingsStarted();
}

final class PrinterSettingsDevicesRefreshRequested
    extends PrinterSettingsEvent {
  const PrinterSettingsDevicesRefreshRequested();
}

final class PrinterSettingsDeviceSelected extends PrinterSettingsEvent {
  const PrinterSettingsDeviceSelected({
    required this.macAddress,
    required this.deviceName,
  });

  final String macAddress;
  final String deviceName;

  @override
  List<Object?> get props => [macAddress, deviceName];
}

final class PrinterSettingsPaperWidthChanged extends PrinterSettingsEvent {
  const PrinterSettingsPaperWidthChanged(this.paperWidthMm);

  final int paperWidthMm;

  @override
  List<Object?> get props => [paperWidthMm];
}

final class PrinterSettingsTestPrintRequested extends PrinterSettingsEvent {
  const PrinterSettingsTestPrintRequested();
}
