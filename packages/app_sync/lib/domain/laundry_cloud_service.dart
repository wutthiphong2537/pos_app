class LaundryRewardRequest {
  const LaundryRewardRequest({
    required this.productId,
    required this.quantity,
  });

  final String productId;
  final int quantity;
}

abstract interface class LaundryCloudService {
  Future<void> reserveRewards({
    required String saleId,
    required String customerId,
    required List<LaundryRewardRequest> rewards,
  });

  Future<void> releaseRewards(String saleId);

  Future<void> reconcileSale(String saleId);

  Future<void> pullServices();

  Future<void> pullCards(String customerId);

  Future<void> pullAll();
}
