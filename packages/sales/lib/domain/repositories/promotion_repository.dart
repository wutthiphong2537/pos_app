import '../promotions/promotion_engine.dart';

abstract interface class PromotionRepository {
  Future<List<PromotionRule>> listRules();
}
