import 'package:app_database/app_database.dart' as db;
import 'package:injectable/injectable.dart';

import '../../domain/promotions/promotion_engine.dart';
import '../../domain/repositories/promotion_repository.dart';

@LazySingleton(as: PromotionRepository)
class PromotionRepositoryImpl implements PromotionRepository {
  PromotionRepositoryImpl(this._promotionDao);

  final db.PromotionDao _promotionDao;

  @override
  Future<List<PromotionRule>> listRules() async {
    final rows = await _promotionDao.getAll();
    return rows
        .map(
          (row) => PromotionRule(
            id: row.id,
            name: row.name,
            isActive: row.isActive,
            startsAt: row.startsAt,
            endsAt: row.endsAt,
            kind: row.kind,
            customerGroup: row.customerGroup,
            productId: row.productId,
            categoryId: row.categoryId,
            discountType: row.discountType,
            amountSatang: row.amountSatang,
            percent: row.percent,
            specialPriceSatang: row.specialPriceSatang,
            minSpendSatang: row.minSpendSatang,
          ),
        )
        .toList();
  }
}
