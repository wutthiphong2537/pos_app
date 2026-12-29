import '../laundry/laundry_math.dart';

abstract interface class LaundryRepository {
  Future<Set<String>> enabledProductIds();

  Future<List<LaundryCardView>> cardsForCustomer(String customerId);

  Future<void> refreshCustomer(String customerId);

  Future<void> reserveRewards({
    required String saleId,
    required String customerId,
    required Map<String, int> rewards,
  });

  Future<void> releaseRewards(String saleId);

  Future<void> recoverAbandonedHold();
}
