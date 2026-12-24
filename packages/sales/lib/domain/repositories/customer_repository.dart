import '../entities/cart_customer_entity.dart';
import '../loyalty/loyalty_points.dart';

abstract interface class CustomerRepository {
  Future<List<CartCustomerEntity>> searchActive(String query);

  /// Active member matching exact [code] (e.g. from `POSCU:` scan).
  Future<CartCustomerEntity?> findActiveByCode(String code);

  /// Active member by id, or `null` when missing / inactive.
  Future<CartCustomerEntity?> findActiveById(String id);

  Future<CartCustomerEntity> createQuick({
    required String name,
    required String phone,
  });

  Future<LoyaltyRules> getLoyaltyRules();

  Future<void> saveLoyaltyRules(LoyaltyRules rules);
}
