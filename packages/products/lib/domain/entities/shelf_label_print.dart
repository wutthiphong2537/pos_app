import 'package:common/common.dart';

import 'product_entity.dart';

const shelfLabelMaxCopies = 99;
const shelfLabelMaxTotal = 400;

/// A `group_price` promotion cached from the web.
class ShelfLabelPromoRule {
  const ShelfLabelPromoRule({
    required this.name,
    required this.group,
    required this.discountType,
    this.productId,
    this.categoryId,
    this.startsAt,
    this.endsAt,
    this.amountSatang,
    this.percent,
    this.specialPriceSatang,
  });

  final String name;
  final String group;
  final String discountType;
  final String? productId;
  final String? categoryId;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int? amountSatang;
  final int? percent;
  final int? specialPriceSatang;

  /// Same per-unit math as the checkout promotion engine in `sales`.
  int discountFor(String id, String? category, int price, DateTime now) {
    if (startsAt != null && now.isBefore(startsAt!)) return 0;
    if (endsAt != null && now.isAfter(endsAt!)) return 0;
    final hasProduct = productId?.isNotEmpty ?? false;
    final hasCategory = categoryId?.isNotEmpty ?? false;
    if (!hasProduct && !hasCategory) return 0;
    if (hasProduct && productId != id) return 0;
    if (hasCategory && categoryId != category) return 0;
    final raw = switch (discountType) {
      'percent' => ((price * (percent ?? 0)) / 100).round(),
      'specialPrice' => price - (specialPriceSatang ?? price),
      _ => amountSatang ?? 0,
    };
    return raw.clamp(0, price);
  }
}

ShelfLabelPromo? resolveShelfLabelPromo({
  required String productId,
  required String? categoryId,
  required int priceSatang,
  required List<ShelfLabelPromoRule> rules,
  required String group,
  required DateTime now,
}) {
  if (priceSatang <= 0) return null;
  ShelfLabelPromoRule? best;
  var bestDiscount = 0;
  for (final rule in rules) {
    if (group != 'best' && rule.group != group) continue;
    final discount = rule.discountFor(productId, categoryId, priceSatang, now);
    if (discount > bestDiscount) {
      best = rule;
      bestDiscount = discount;
    }
  }
  if (best == null) return null;
  return ShelfLabelPromo(
    priceSatang: priceSatang - bestDiscount,
    group: best.group,
    name: best.name,
    endsAt: best.endsAt,
  );
}

/// Everything needed to fill labels in one print session.
class ShelfLabelPrintContext {
  const ShelfLabelPrintContext({
    required this.settings,
    required this.storeName,
    required this.printedAt,
    this.locations = const {},
    this.categories = const {},
    this.promos = const [],
  });

  final ShelfLabelSettings settings;
  final String storeName;
  final DateTime printedAt;
  final Map<String, String> locations;
  final Map<String, String> categories;
  final List<ShelfLabelPromoRule> promos;

  ShelfLabelData dataFor(ProductEntity product, ShelfLabelLayout layout) {
    final price = (product.price * 100).round();
    return ShelfLabelData(
      name: product.name,
      priceSatang: price,
      printedAt: printedAt,
      unit: product.unit,
      barcode: product.barcode ?? '',
      sku: product.sku ?? '',
      category: categories[product.categoryId] ?? product.categoryName ?? '',
      location: locations[product.primaryLocationId] ?? '',
      storeName: storeName,
      promo: resolveShelfLabelPromo(
        productId: product.id,
        categoryId: product.categoryId,
        priceSatang: price,
        rules: promos,
        group: layout.promoGroup,
        now: printedAt,
      ),
    );
  }
}

class ShelfLabelPrintItem {
  const ShelfLabelPrintItem(this.data, this.copies);

  final ShelfLabelData data;
  final int copies;
}

enum ShelfLabelOutput { print, share }
