import 'dart:convert';

import 'package:app_database/app_database.dart';
import 'package:app_sync/app_sync.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/laundry/laundry_math.dart';
import '../../domain/repositories/laundry_repository.dart';

@LazySingleton(as: LaundryRepository)
class LaundryRepositoryImpl implements LaundryRepository {
  LaundryRepositoryImpl(this._laundryDao, this._saleDao, this._cloud);

  static const _holdKey = 'laundry_hold_sale_id';

  final LaundryDao _laundryDao;
  final SaleDao _saleDao;
  final LaundryCloudService _cloud;

  @override
  Future<Set<String>> enabledProductIds() async {
    final rows = await _laundryDao.listEnabledServices();
    return {for (final row in rows) row.productId};
  }

  @override
  Future<List<LaundryCardView>> cardsForCustomer(String customerId) async {
    final services = await _laundryDao.listServices();
    final cards = await _laundryDao.listCards(customerId);
    final pending = await _pendingPaidQty(customerId);
    final byId = {for (final card in cards) card.productId: card};
    final serviceIds = {for (final row in services) row.productId};
    final ids = {
      ...services.where((row) => row.enabled).map((row) => row.productId),
      ...byId.keys.where(serviceIds.contains),
      ...pending.keys.where(serviceIds.contains),
    };
    return [
      for (final productId in ids)
        laundryCardView(
          productId: productId,
          name:
              byId[productId]?.name ??
              services
                  .where((row) => row.productId == productId)
                  .map((row) => row.name)
                  .firstOrNull ??
              productId,
          balance: byId[productId]?.balance ?? 0,
          goal: services
              .where((row) => row.productId == productId)
              .map((row) => row.goal)
              .firstOrNull,
          rewardProductId: services
              .where((row) => row.productId == productId)
              .map((row) => row.rewardProductId)
              .firstOrNull,
          rewardProductName: services
              .where((row) => row.productId == productId)
              .map((row) => row.rewardProductName)
              .firstOrNull,
          rewardQuantity: services
              .where((row) => row.productId == productId)
              .map((row) => row.rewardQuantity)
              .firstOrNull,
          pendingStamps: pending[productId] ?? 0,
          color: services
              .where((row) => row.productId == productId)
              .map((row) => row.color)
              .firstOrNull,
        ),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<void> refreshCustomer(String customerId) async {
    try {
      await _cloud.pullServices();
      await _cloud.pullCards(customerId);
    } on Object {
      // Keep the last cached cards when offline.
    }
  }

  @override
  Future<void> reserveRewards({
    required String saleId,
    required String customerId,
    required Map<String, int> rewards,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_holdKey, saleId);
    await _cloud.reserveRewards(
      saleId: saleId,
      customerId: customerId,
      rewards: [
        for (final entry in rewards.entries)
          LaundryRewardRequest(productId: entry.key, quantity: entry.value),
      ],
    );
  }

  @override
  Future<void> releaseRewards(String saleId) async {
    await _cloud.releaseRewards(saleId);
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_holdKey) == saleId) {
      await prefs.remove(_holdKey);
    }
  }

  @override
  Future<void> recoverAbandonedHold() async {
    final prefs = await SharedPreferences.getInstance();
    final saleId = prefs.getString(_holdKey);
    if (saleId == null || saleId.isEmpty) return;
    final sale = await _saleDao.findById(saleId);
    if (sale != null) {
      await prefs.remove(_holdKey);
      return;
    }
    try {
      await releaseRewards(saleId);
    } on Object {
      // Retry on the next sales screen open.
    }
  }

  Future<Map<String, int>> _pendingPaidQty(String customerId) async {
    final sales = await _laundryDao.pendingLaundrySales(customerId);
    final pending = <String, int>{};
    for (final sale in sales) {
      final decoded = jsonDecode(sale.laundryJson);
      if (decoded is! List) continue;
      for (final item in decoded) {
        if (item is! Map) continue;
        final productId = item['productId'];
        final paidQty = item['paidQty'];
        if (productId is! String || paidQty is! num) continue;
        pending[productId] = (pending[productId] ?? 0) + paidQty.toInt();
      }
    }
    return pending;
  }
}
