import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/printer_settings_repository.dart';

@LazySingleton(as: PrinterSettingsRepository)
class PrinterSettingsRepositoryImpl implements PrinterSettingsRepository {
  const PrinterSettingsRepositoryImpl(this._prefs);

  static const _macKey = 'printer_mac_address';
  static const _paperWidthKey = 'printer_paper_width_mm';

  final SharedPreferences _prefs;

  @override
  Future<String?> getPrinterMacAddress() async {
    return _prefs.getString(_macKey);
  }

  @override
  Future<void> savePrinterMacAddress(String? macAddress) async {
    if (macAddress == null || macAddress.isEmpty) {
      await _prefs.remove(_macKey);
      return;
    }

    await _prefs.setString(_macKey, macAddress);
  }

  @override
  Future<int> getPaperWidthMm() async {
    return _prefs.getInt(_paperWidthKey) ?? 58;
  }

  @override
  Future<bool> hasSavedPaperWidth() async {
    return _prefs.containsKey(_paperWidthKey);
  }

  @override
  Future<void> savePaperWidthMm(int paperWidthMm) async {
    await _prefs.setInt(_paperWidthKey, paperWidthMm);
  }
}
