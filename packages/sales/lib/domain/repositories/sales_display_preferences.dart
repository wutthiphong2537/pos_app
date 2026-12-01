abstract interface class SalesDisplayPreferences {
  Future<bool> getShowCartImages();

  Future<void> setShowCartImages(bool value);

  /// Ordered product ids for sales quick keys (ปุ่มลัด).
  Future<List<String>> getQuickKeyOrder();

  Future<void> setQuickKeyOrder(List<String> productIds);
}
