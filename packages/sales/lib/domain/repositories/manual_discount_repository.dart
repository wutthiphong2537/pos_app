import '../manual_discount/manual_discount_engine.dart';

class ManualDiscountApproval {
  const ManualDiscountApproval({required this.uid, required this.displayName});

  final String uid;
  final String displayName;
}

abstract interface class ManualDiscountRepository {
  Future<ManualDiscountRules> getRules();

  Future<void> saveRules(ManualDiscountRules rules);

  Future<bool> currentSessionIsManager();

  Future<ManualDiscountApproval> verifyManager({
    required String email,
    required String password,
  });
}
