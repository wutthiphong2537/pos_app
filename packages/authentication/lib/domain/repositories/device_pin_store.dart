abstract interface class DevicePinStore {
  Future<bool> matchesUid(String uid);

  Future<String?> readUid();

  Future<String?> readHash();

  Future<void> save({required String uid, required String hash});
}
