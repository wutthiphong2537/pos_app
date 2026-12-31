import 'package:flutter_test/flutter_test.dart';
import 'package:products/domain/entities/category_entity.dart';
import 'package:products/domain/entities/product_entity.dart';
import 'package:products/domain/repositories/product_repository.dart';
import 'package:products/domain/usecases/get_product_usecase.dart';
import 'package:sales/domain/entities/cart_customer_entity.dart';
import 'package:sales/domain/entities/cart_item_entity.dart';
import 'package:sales/domain/laundry/laundry_math.dart';
import 'package:sales/domain/loyalty/loyalty_points.dart';
import 'package:sales/domain/manual_discount/manual_discount_engine.dart';
import 'package:sales/domain/promotions/promotion_engine.dart';
import 'package:sales/domain/repositories/coupon_repository.dart';
import 'package:sales/domain/repositories/customer_repository.dart';
import 'package:sales/domain/repositories/laundry_repository.dart';
import 'package:sales/domain/repositories/manual_discount_repository.dart';
import 'package:sales/domain/repositories/promotion_repository.dart';
import 'package:sales/presentation/bloc/cart/cart_bloc.dart';
import 'package:sales/presentation/bloc/cart/cart_event.dart';
import 'package:sales/presentation/bloc/cart/cart_state.dart';

void main() {
  late _FakeLaundryRepository laundry;
  late CartBloc bloc;

  const member = CartCustomerEntity(
    id: 'c1',
    code: 'CU000001',
    name: 'สมหญิง',
    phone: '0800000000',
    pointsBalance: 10,
  );
  const otherMember = CartCustomerEntity(
    id: 'c2',
    code: 'CU000002',
    name: 'สมชาย',
    phone: '0800000001',
    pointsBalance: 4,
  );

  setUp(() {
    laundry = _FakeLaundryRepository();
    bloc = CartBloc(
      _FakePromotionRepository(),
      _FakeManualDiscountRepository(),
      _FakeCouponRepository(),
      laundry,
      GetProductUseCase(_FakeProductRepository()),
      _FakeCustomerRepository(),
    );
  });

  tearDown(() => bloc.close());

  Future<CartReady> dispatch(CartEvent event) async {
    final done = bloc.stream.firstWhere((state) => state is CartReady);
    bloc.add(event);
    return await done as CartReady;
  }

  Future<CartReady> applyReward() async {
    await dispatch(CartProductAdded(_washProduct));
    await dispatch(const CartCustomerSet(member));
    return dispatch(
      const CartLaundryFreeSet(cardProductId: 'wash', rewardCount: 1),
    );
  }

  test('same member refresh keeps applied stamp-card rewards', () async {
    final applied = await applyReward();
    expect(_rewardLine(applied).laundryFreeQuantity, 1);
    expect(_rewardLine(applied).subtotal, 0);

    final refreshed = await dispatch(const CartCustomerSet(member));
    expect(refreshed.customer?.id, member.id);
    expect(_rewardLine(refreshed).laundryFreeQuantity, 1);
    expect(_rewardLine(refreshed).quantity, 1);
    expect(_rewardLine(refreshed).subtotal, 0);
  });

  test('same member refresh keeps paid units beside the reward', () async {
    await applyReward();
    await dispatch(CartProductAdded(_rewardProduct));

    final refreshed = await dispatch(const CartCustomerSet(member));
    expect(_rewardLine(refreshed).quantity, 2);
    expect(_rewardLine(refreshed).laundryFreeQuantity, 1);
    expect(_rewardLine(refreshed).paidQuantity, 1);
    expect(_rewardLine(refreshed).subtotal, 40);
  });

  test('same member refresh caps rewards to remaining card rights', () async {
    await applyReward();
    laundry.cards = [
      laundryCardView(
        productId: 'wash',
        name: 'ซักผ้า',
        balance: 0,
        goal: 10,
        rewardProductId: 'softener',
        rewardProductName: 'น้ำยาปรับผ้านุ่ม',
        rewardQuantity: 1,
      ),
    ];

    final refreshed = await dispatch(const CartCustomerSet(member));
    expect(
      refreshed.items.where((item) => item.productId == 'softener'),
      isEmpty,
    );
    expect(refreshed.items.single.productId, 'wash');
  });

  test('changing or clearing the member removes stamp-card rewards', () async {
    await applyReward();

    final switched = await dispatch(const CartCustomerSet(otherMember));
    expect(switched.customer?.id, otherMember.id);
    expect(
      switched.items.where((item) => item.laundryFreeQuantity > 0),
      isEmpty,
    );
    expect(switched.items.single.productId, 'wash');

    await dispatch(const CartCustomerSet(member));
    await dispatch(
      const CartLaundryFreeSet(cardProductId: 'wash', rewardCount: 1),
    );
    final cleared = await dispatch(const CartCustomerSet(null));
    expect(cleared.customer, isNull);
    expect(
      cleared.items.where((item) => item.laundryFreeQuantity > 0),
      isEmpty,
    );
    expect(cleared.items.single.productId, 'wash');
  });
}

CartItemEntity _rewardLine(CartReady state) =>
    state.items.where((item) => item.productId == 'softener').single;

final _now = DateTime(2026, 12, 31);

final _washProduct = ProductEntity(
  id: 'wash',
  name: 'ซักผ้า',
  unit: 'ครั้ง',
  price: 50,
  stock: 20,
  isActive: true,
  createdAt: _now,
  updatedAt: _now,
);

final _rewardProduct = ProductEntity(
  id: 'softener',
  name: 'น้ำยาปรับผ้านุ่ม',
  unit: 'ขวด',
  price: 40,
  stock: 20,
  isActive: true,
  createdAt: _now,
  updatedAt: _now,
);

class _FakeLaundryRepository implements LaundryRepository {
  List<LaundryCardView> cards = [
    laundryCardView(
      productId: 'wash',
      name: 'ซักผ้า',
      balance: 10,
      goal: 10,
      rewardProductId: 'softener',
      rewardProductName: 'น้ำยาปรับผ้านุ่ม',
      rewardQuantity: 1,
    ),
  ];

  @override
  Future<Set<String>> enabledProductIds() async => {'wash'};

  @override
  Future<List<LaundryCardView>> cardsForCustomer(String customerId) async =>
      cards;

  @override
  Future<void> refreshCustomer(String customerId) async {}

  @override
  Future<void> reserveRewards({
    required String saleId,
    required String customerId,
    required Map<String, int> rewards,
  }) async {}

  @override
  Future<void> releaseRewards(String saleId) async {}

  @override
  Future<void> recoverAbandonedHold() async {}
}

class _FakePromotionRepository implements PromotionRepository {
  @override
  Future<List<PromotionRule>> listRules() async => const [];
}

class _FakeManualDiscountRepository implements ManualDiscountRepository {
  @override
  Future<ManualDiscountRules> getRules() async => ManualDiscountRules.defaults;

  @override
  Future<void> saveRules(ManualDiscountRules rules) async {}

  @override
  Future<bool> currentSessionIsManager() async => false;

  @override
  Future<ManualDiscountApproval> verifyManager({
    required String email,
    required String password,
  }) async => const ManualDiscountApproval(uid: 'm1', displayName: 'ผู้จัดการ');
}

class _FakeCouponRepository implements CouponRepository {
  @override
  Future<ReceiptCouponOffer?> findReceiptCouponOffer() async => null;

  @override
  Future<CouponLookup> lookup({
    required String code,
    String? customerId,
  }) async {
    return const CouponLookup(
      coupon: null,
      campaign: null,
      customerUseCount: 0,
    );
  }

  @override
  Future<List<CouponCampaignSummary>> listCampaigns() async => const [];

  @override
  Future<List<PrintableCoupon>> listPrintable(String campaignId) async =>
      const [];

  @override
  Future<List<PrintableCoupon>> issueUniqueCoupons({
    required String campaignId,
    required int count,
  }) async => const [];

  @override
  Future<void> voidUnusedCoupon(String code) async {}
}

class _FakeCustomerRepository implements CustomerRepository {
  @override
  Future<List<CartCustomerEntity>> searchActive(String query) async => const [];

  @override
  Future<CartCustomerEntity?> findActiveByCode(String code) async => null;

  @override
  Future<CartCustomerEntity?> findActiveById(String id) async => null;

  @override
  Future<CartCustomerEntity> createQuick({
    required String name,
    required String phone,
  }) async => throw UnimplementedError();

  @override
  Future<LoyaltyRules> getLoyaltyRules() async => LoyaltyRules.defaults;

  @override
  Future<void> saveLoyaltyRules(LoyaltyRules rules) async {}
}

class _FakeProductRepository implements ProductRepository {
  @override
  Stream<List<ProductEntity>> watchProducts() => const Stream.empty();

  @override
  Stream<List<ProductEntity>> watchActiveProducts() => const Stream.empty();

  @override
  Future<ProductEntity?> getProductById(String id) async {
    if (id == _rewardProduct.id) return _rewardProduct;
    if (id == _washProduct.id) return _washProduct;
    return null;
  }

  @override
  Future<ProductEntity?> findByBarcode(String barcode) async => null;

  @override
  Future<ProductEntity?> findBySku(String sku) async => null;

  @override
  Future<List<CategoryEntity>> getCategories() async => const [];

  @override
  Future<String?> resolveCategoryId(String? categoryName) async => null;

  @override
  Future<void> saveProduct(
    ProductEntity product, {
    String? pendingImagePath,
    bool removeImage = false,
  }) async {}

  @override
  Future<void> deactivateProduct(String id) async {}

  @override
  Future<List<ProductEntity>> getProductsForExport({
    String? categoryId,
    bool includeInactive = true,
  }) async => const [];
}
