import '../entities/cart_customer_entity.dart';
import '../loyalty/loyalty_points.dart';

abstract interface class CustomerRepository {
  Future<List<CartCustomerEntity>> searchActive(String query);

  Future<CartCustomerEntity> createQuick({
    required String name,
    required String phone,
  });

  Future<LoyaltyRules> getLoyaltyRules();

  Future<void> saveLoyaltyRules(LoyaltyRules rules);
}
