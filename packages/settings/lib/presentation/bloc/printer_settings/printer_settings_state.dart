import 'package:equatable/equatable.dart';

class PrinterDeviceOption extends Equatable {
  const PrinterDeviceOption({required this.name, required this.macAddress});

  final String name;
  final String macAddress;

  @override
  List<Object?> get props => [name, macAddress];
}

sealed class PrinterSettingsState extends Equatable {
  const PrinterSettingsState();

  @override
  List<Object?> get props => [];
}

final class PrinterSettingsInitial extends PrinterSettingsState {
  const PrinterSettingsInitial();
}

final class PrinterSettingsReady extends PrinterSettingsState {
  const PrinterSettingsReady({
    required this.devices,
    this.selectedMacAddress,
    this.selectedDeviceName,
    this.paperWidthMm = 58,
    this.builtInPrinterReady = false,
    this.builtInPrinterMessage,
    this.isRefreshingDevices = false,
    this.isPrintingTest = false,
    this.message,
  });

  final List<PrinterDeviceOption> devices;
  final String? selectedMacAddress;
  final String? selectedDeviceName;
  final int paperWidthMm;
  final bool builtInPrinterReady;
  final String? builtInPrinterMessage;
  final bool isRefreshingDevices;
  final bool isPrintingTest;
  final String? message;

  PrinterSettingsReady copyWith({
    List<PrinterDeviceOption>? devices,
    String? selectedMacAddress,
    String? selectedDeviceName,
    int? paperWidthMm,
    bool? builtInPrinterReady,
    String? builtInPrinterMessage,
    bool? isRefreshingDevices,
    bool? isPrintingTest,
    String? message,
    bool clearMessage = false,
  }) {
    return PrinterSettingsReady(
      devices: devices ?? this.devices,
      selectedMacAddress: selectedMacAddress ?? this.selectedMacAddress,
      selectedDeviceName: selectedDeviceName ?? this.selectedDeviceName,
      paperWidthMm: paperWidthMm ?? this.paperWidthMm,
      builtInPrinterReady: builtInPrinterReady ?? this.builtInPrinterReady,
      builtInPrinterMessage:
          builtInPrinterMessage ?? this.builtInPrinterMessage,
      isRefreshingDevices: isRefreshingDevices ?? this.isRefreshingDevices,
      isPrintingTest: isPrintingTest ?? this.isPrintingTest,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    devices,
    selectedMacAddress,
    selectedDeviceName,
    paperWidthMm,
    builtInPrinterReady,
    builtInPrinterMessage,
    isRefreshingDevices,
    isPrintingTest,
    message,
  ];
}

final class PrinterSettingsFailure extends PrinterSettingsState {
  const PrinterSettingsFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
