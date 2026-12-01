abstract interface class RememberedLoginStore {
  Future<bool> readRememberMe();

  Future<String?> readEmail();

  Future<void> saveEmail(String email);

  Future<void> clear();
}
