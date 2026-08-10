import 'package:common/common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:sales/domain/entities/cart_item_entity.dart';
import 'package:sales/domain/usecases/print_receipt_usecase.dart';

import 'printer_settings_event.dart';
import 'printer_settings_state.dart';

@injectable
class PrinterSettingsBloc
    extends Bloc<PrinterSettingsEvent, PrinterSettingsState> {
  PrinterSettingsBloc(
    this._printerSettings,
    this._printReceiptUseCase,
  ) : super(const PrinterSettingsInitial()) {
    on<PrinterSettingsStarted>(_onStarted);
    on<PrinterSettingsDevicesRefreshRequested>(_onDevicesRefreshRequested);
    on<PrinterSettingsDeviceSelected>(_onDeviceSelected);
    on<PrinterSettingsPaperWidthChanged>(_onPaperWidthChanged);
    on<PrinterSettingsTestPrintRequested>(_onTestPrintRequested);
  }

  final PrinterSettingsRepository _printerSettings;
  final PrintReceiptUseCase _printReceiptUseCase;

  Future<void> _onStarted(
    PrinterSettingsStarted event,
    Emitter<PrinterSettingsState> emit,
  ) async {
    try {
      final macAddress = await _printerSettings.getPrinterMacAddress();
      final paperWidthMm = await _printerSettings.getPaperWidthMm();
      final devices = await _loadDevices();

      emit(
        PrinterSettingsReady(
          devices: devices,
          selectedMacAddress: macAddress,
          selectedDeviceName: _deviceNameForMac(devices, macAddress),
          paperWidthMm: paperWidthMm,
        ),
      );
    } on Object catch (error) {
      emit(PrinterSettingsFailure(error.toString()));
    }
  }

  Future<void> _onDevicesRefreshRequested(
    PrinterSettingsDevicesRefreshRequested event,
    Emitter<PrinterSettingsState> emit,
  ) async {
    final current = state;
    if (current is! PrinterSettingsReady) {
      return;
    }

    emit(current.copyWith(isRefreshingDevices: true, clearMessage: true));

    try {
      final devices = await _loadDevices();
      emit(
        current.copyWith(
          devices: devices,
          isRefreshingDevices: false,
          selectedDeviceName: _deviceNameForMac(
            devices,
            current.selectedMacAddress,
          ),
          message: devices.isEmpty
              ? 'ไม่พบเครื่องพิมพ์ที่จับคู่แล้ว — จับคู่ใน Bluetooth ก่อน'
              : 'อัปเดตรายการเครื่องพิมพ์แล้ว',
        ),
      );
    } on Object catch (error) {
      emit(
        current.copyWith(
          isRefreshingDevices: false,
          message: error.toString(),
        ),
      );
    }
  }

  Future<void> _onDeviceSelected(
    PrinterSettingsDeviceSelected event,
    Emitter<PrinterSettingsState> emit,
  ) async {
    final current = state;
    if (current is! PrinterSettingsReady) {
      return;
    }

    if (event.macAddress.isEmpty) {
      await _printerSettings.savePrinterMacAddress(null);
      emit(
        current.copyWith(
          selectedMacAddress: null,
          selectedDeviceName: null,
          message: 'ล้างการเลือกเครื่องพิมพ์แล้ว',
        ),
      );
      return;
    }

    await _printerSettings.savePrinterMacAddress(event.macAddress);
    emit(
      current.copyWith(
        selectedMacAddress: event.macAddress,
        selectedDeviceName: event.deviceName,
        message: 'บันทึกเครื่องพิมพ์แล้ว',
        clearMessage: false,
      ),
    );
  }

  Future<void> _onPaperWidthChanged(
    PrinterSettingsPaperWidthChanged event,
    Emitter<PrinterSettingsState> emit,
  ) async {
    final current = state;
    if (current is! PrinterSettingsReady) {
      return;
    }

    await _printerSettings.savePaperWidthMm(event.paperWidthMm);
    emit(
      current.copyWith(
        paperWidthMm: event.paperWidthMm,
        message: 'บันทึกขนาดกระดาษ ${event.paperWidthMm}mm แล้ว',
      ),
    );
  }

  Future<void> _onTestPrintRequested(
    PrinterSettingsTestPrintRequested event,
    Emitter<PrinterSettingsState> emit,
  ) async {
    final current = state;
    if (current is! PrinterSettingsReady) {
      return;
    }

    emit(current.copyWith(isPrintingTest: true, clearMessage: true));

    try {
      await _printReceiptUseCase(CompletedSaleEntity.sample());
      emit(
        current.copyWith(
          isPrintingTest: false,
          message: current.selectedMacAddress == null
              ? 'พิมพ์ทดสอบไปที่ console (ยังไม่ได้เลือกเครื่องพิมพ์)'
              : 'ส่งใบเสร็จทดสอบแล้ว',
        ),
      );
    } on Object catch (error) {
      emit(
        current.copyWith(
          isPrintingTest: false,
          message: error.toString(),
        ),
      );
    }
  }

  Future<List<PrinterDeviceOption>> _loadDevices() async {
    final bluetoothEnabled = await PrintBluetoothThermal.bluetoothEnabled;
    if (!bluetoothEnabled) {
      throw StateError('กรุณาเปิด Bluetooth ก่อน');
    }

    final devices = await PrintBluetoothThermal.pairedBluetooths;
    return devices
        .map(
          (device) => PrinterDeviceOption(
            name: device.name,
            macAddress: device.macAdress,
          ),
        )
        .toList();
  }

  String? _deviceNameForMac(
    List<PrinterDeviceOption> devices,
    String? macAddress,
  ) {
    if (macAddress == null) {
      return null;
    }

    for (final device in devices) {
      if (device.macAddress == macAddress) {
        return device.name;
      }
    }

    return macAddress;
  }
}
