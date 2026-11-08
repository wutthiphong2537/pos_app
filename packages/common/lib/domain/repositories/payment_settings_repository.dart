abstract interface class PaymentSettingsRepository {
  Future<String?> getPromptPayId();

  Future<void> savePromptPayId(String? promptPayId);
}
