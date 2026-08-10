abstract interface class PrinterSettingsRepository {
  Future<String?> getPrinterMacAddress();

  Future<void> savePrinterMacAddress(String? macAddress);

  Future<int> getPaperWidthMm();

  Future<void> savePaperWidthMm(int paperWidthMm);
}
