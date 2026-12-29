import 'dart:convert';

import 'package:app_database/app_database.dart' as db;
import 'package:app_sync/app_sync.dart';
import 'package:common/common.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/coupons/coupon_code.dart';
import '../../../domain/coupons/coupon_engine.dart';
import '../../../domain/customer_group.dart';
import '../../../domain/entities/cart_customer_entity.dart';
import '../../../domain/entities/cart_item_entity.dart';
import '../../../domain/entities/payment_method.dart';
import '../../../domain/entities/sale_summary_entity.dart';
import '../../../domain/loyalty/loyalty_points.dart';
import '../../../domain/manual_discount/manual_discount_engine.dart';
import '../../../domain/promotions/promotion_engine.dart';
import '../../../domain/repositories/coupon_repository.dart';
import '../../../domain/repositories/manual_discount_repository.dart';
import '../../../domain/repositories/promotion_repository.dart';

abstract interface class SaleLocalDataSource {
  Future<CompletedSaleEntity> completeSale({
    required List<CartItemEntity> items,
    required double amountReceived,
    required PaymentMethod paymentMethod,
    CartCustomerEntity? customer,
    int pointsToRedeem = 0,
    ManualDiscountCheckout manualDiscount = const ManualDiscountCheckout(),
    String? couponCode,
    String? saleId,
  });

  Future<List<SaleSummaryEntity>> getRecentSales({int limit = 50});

  Future<void> voidSale(String saleId);

  Future<void> attachReceiptCoupon({
    required String saleId,
    required String code,
  });
}

@LazySingleton(as: SaleLocalDataSource)
class SaleLocalDataSourceImpl implements SaleLocalDataSource {
  SaleLocalDataSourceImpl(
    this._saleDao,
    this._productDao,
    this._syncOutboxDao,
    this._batchDao,
    this._stockByLocationDao,
    this._customerDao,
    this._promotionRepository,
    this._manualDiscountRepository,
    this._couponRepository,
    this._couponDao,
    this._cloudAccountService,
    this._laundryDao,
  );

  final db.SaleDao _saleDao;
  final db.ProductDao _productDao;
  final db.SyncOutboxDao _syncOutboxDao;
  final db.ProductBatchDao _batchDao;
  final db.ProductStockByLocationDao _stockByLocationDao;
  final db.CustomerDao _customerDao;
  final PromotionRepository _promotionRepository;
  final ManualDiscountRepository _manualDiscountRepository;
  final CouponRepository _couponRepository;
  final db.CouponDao _couponDao;
  final CloudAccountService _cloudAccountService;
  final db.LaundryDao _laundryDao;
  final Uuid _uuid = const Uuid();

  @override
  Future<CompletedSaleEntity> completeSale({
    required List<CartItemEntity> items,
    required double amountReceived,
    required PaymentMethod paymentMethod,
    CartCustomerEntity? customer,
    int pointsToRedeem = 0,
    ManualDiscountCheckout manualDiscount = const ManualDiscountCheckout(),
    String? couponCode,
    String? saleId,
  }) async {
    if (items.isEmpty) {
      throw const UnknownException(message: 'ตะกร้าว่าง ไม่สามารถชำระเงินได้');
    }

    final subtotal = items.fold<double>(0, (sum, item) => sum + item.subtotal);

    final promoLines = <PromoLineInput>[];
    for (final item in items) {
      final product = await _productDao.findById(item.productId);
      promoLines.add(
        PromoLineInput(
          productId: item.productId,
          categoryId: product?.categoryId ?? item.categoryId,
          quantity: item.paidQuantity,
          unitPriceSatang: bahtToSatang(item.unitPrice),
        ),
      );
    }
    CartCustomerEntity? attached = customer;
    if (attached != null) {
      final fresh = await _customerDao.findById(attached.id);
      attached = CartCustomerEntity(
        id: attached.id,
        code: fresh?.code ?? attached.code,
        name: fresh?.name ?? attached.name,
        phone: fresh?.phone ?? attached.phone,
        pointsBalance: fresh?.pointsBalance ?? attached.pointsBalance,
        customerGroup: parseCustomerGroup(
          fresh?.customerGroup ?? attached.customerGroup,
        ),
      );
    }
    final promoRules = await _promotionRepository.listRules();
    final promoNow = DateTime.now();
    final promo = applyPromotions(
      lines: promoLines,
      promotions: promoRules,
      now: promoNow,
      memberGroup: attached?.customerGroup,
    );
    final afterPromo = promo.afterPromoBaht;
    CouponApplyResult coupon = CouponApplyResult.empty;
    final requestedCoupon = couponCode == null
        ? ''
        : normalizeCouponCode(parseCouponScan(couponCode) ?? couponCode);
    if (requestedCoupon.isNotEmpty) {
      if (attached == null) {
        throw const UnknownException(
          message: 'ใช้คูปองได้เมื่อเลือกสมาชิกแล้วเท่านั้น',
        );
      }
      final lookup = await _couponRepository.lookup(
        code: requestedCoupon,
        customerId: attached.id,
      );
      final remaining = afterPromoLineSatangs(
        lines: promoLines,
        promotions: promoRules,
        now: promoNow,
        memberGroup: attached.customerGroup,
      );
      final input = CouponValidateInput(
        code: requestedCoupon,
        coupon: lookup.coupon,
        campaign: lookup.campaign,
        now: promoNow,
        afterPromoSatang: bahtToSatang(afterPromo),
        lines: [
          for (var i = 0; i < items.length; i++)
            CouponLineInput(
              productId: items[i].productId,
              categoryId: promoLines[i].categoryId ?? items[i].categoryId,
              lineSatang: remaining[i],
            ),
        ],
        customerId: attached.id,
        customerGroup: attached.customerGroup,
        customerUseCount: lookup.customerUseCount,
      );
      final couponError = validateCoupon(input);
      if (couponError != null) {
        throw UnknownException(message: couponError);
      }
      coupon = applyCoupon(input: input);
    }
    final afterCoupon = (afterPromo - coupon.discountBaht).clamp(0, afterPromo);
    final discountRules = await _manualDiscountRepository.getRules();
    final manual = applyManualDiscounts(
      lines: [
        for (final item in items)
          ManualDiscountLineInput(
            productId: item.productId,
            lineBaht: item.subtotal,
            kind: item.manualDiscountKind,
            value: item.manualDiscountValue,
            reason: item.manualDiscountReason,
          ),
      ],
      afterPromoBaht: afterCoupon.toDouble(),
      billKind: manualDiscount.billKind,
      billValue: manualDiscount.billValue,
      billReason: manualDiscount.billReason,
    );
    if (manual.totalBaht > 0 && !discountRules.enabled) {
      throw const UnknownException(message: 'ร้านปิดการลดมือแล้ว');
    }
    final reasonError = validateManualDiscountReasons(
      rules: discountRules,
      applied: manual,
    );
    if (reasonError != null) {
      throw UnknownException(message: reasonError);
    }
    final limitError = manualDiscountLimitError(
      rules: discountRules,
      applied: manual,
    );
    if (limitError != null) {
      throw UnknownException(message: limitError);
    }
    final afterManual = manual.afterManualBaht(afterCoupon.toDouble());
    final lineDiscountByProduct = {
      for (final line in manual.lines) line.productId: line.discountBaht,
    };

    final settingsRow = await _customerDao.getLoyaltySettings();
    final rules = settingsRow == null
        ? LoyaltyRules.defaults
        : LoyaltyRules(
            earnEnabled: settingsRow.earnEnabled,
            earnBahtPerPoint: settingsRow.earnBahtPerPoint,
            redeemEnabled: settingsRow.redeemEnabled,
            redeemBahtPerPoint: settingsRow.redeemBahtPerPoint,
          );

    var pointsRedeemed = 0;
    var pointsDiscount = 0.0;
    var pointsEarned = 0;

    if (attached != null) {
      final balance = attached.pointsBalance;
      final redeem = calculateRedeemDiscount(
        pointsRedeemed: pointsToRedeem,
        pointsBalance: balance,
        subtotalBaht: afterManual,
        rules: rules,
      );
      pointsRedeemed = redeem.points;
      pointsDiscount = redeem.discountBaht;
      final payable = afterManual - pointsDiscount;
      var eligibleLineNet = 0.0;
      var totalLineNet = 0.0;
      for (final item in items) {
        final product = await _productDao.findById(item.productId);
        final lineNet =
            item.subtotal - (lineDiscountByProduct[item.productId] ?? 0);
        final safeNet = lineNet < 0 ? 0.0 : lineNet;
        totalLineNet += safeNet;
        if (product == null || product.earnsPoints) {
          eligibleLineNet += safeNet;
        }
      }
      pointsEarned = calculateEarnedPoints(
        netBahtAfterDiscount: eligibleEarnBaseBaht(
          payable: payable,
          eligibleLineNet: eligibleLineNet,
          totalLineNet: totalLineNet,
        ),
        rules: rules,
      );
    }

    final totalAmount = afterManual - pointsDiscount;
    if (amountReceived < totalAmount) {
      throw const UnknownException(message: 'ยอดที่รับน้อยกว่ายอดชำระ');
    }

    for (final item in items) {
      final product = await _productDao.findById(item.productId);
      if (product == null) {
        throw UnknownException(message: 'ไม่พบสินค้า: ${item.productName}');
      }
    }

    final resolvedSaleId = saleId ?? _uuid.v4();
    final now = DateTime.now();
    final changeAmount = paymentMethod.recordsChange
        ? amountReceived - totalAmount
        : 0.0;

    final laundryServices = await _laundryDao.listServices();
    final laundryLines = <Map<String, Object>>[];
    final laundrySummary = <String>[];
    if (attached != null) {
      for (final service in laundryServices) {
        final earn = items
            .where((item) => item.productId == service.productId)
            .firstOrNull;
        final reward = items
            .where(
              (item) =>
                  item.productId == service.rewardProductId &&
                  (service.rewardProductId == service.productId ||
                      item.laundryCardProductId == service.productId),
            )
            .firstOrNull;
        final lineNet = earn == null
            ? 0.0
            : earn.subtotal - (lineDiscountByProduct[earn.productId] ?? 0);
        final stampPaid =
            service.enabled && earn != null && totalAmount > 0 && lineNet > 0
            ? earn.paidQuantity
            : 0;
        final rewardUnits = reward?.laundryFreeQuantity ?? 0;
        final rewardQuantity = service.rewardQuantity < 1
            ? 1
            : service.rewardQuantity;
        final freeQty = rewardUnits ~/ rewardQuantity;
        if (stampPaid <= 0 && freeQty <= 0) continue;
        final rewardPrice = reward?.unitPrice ?? earn?.unitPrice ?? 0;
        laundryLines.add({
          'productId': service.productId,
          'paidQty': stampPaid,
          'freeQty': freeQty,
          'rewardSatang': bahtToSatang(rewardPrice * rewardUnits),
          'goal': service.goal < 2 ? 10 : service.goal,
          'rewardProductId': service.rewardProductId,
          'rewardQuantity': rewardQuantity,
        });
        if (stampPaid > 0) {
          laundrySummary.add('${service.name}: ได้ $stampPaid ตรา');
        }
        if (freeQty > 0) {
          laundrySummary.add(
            '${service.name}: ใช้สิทธิ์ $freeQty ครั้ง ได้ ${service.rewardProductName}',
          );
        }
      }
    }

    final sale = db.SalesCompanion.insert(
      id: resolvedSaleId,
      totalAmount: totalAmount,
      cashReceived: Value(amountReceived),
      changeAmount: Value(changeAmount),
      paymentMethod: Value(paymentMethod.name),
      customerId: Value(attached?.id),
      customerCode: Value(attached?.code),
      customerName: Value(attached?.name),
      pointsRedeemed: Value(pointsRedeemed),
      pointsEarned: Value(pointsEarned),
      pointsDiscount: Value(pointsDiscount),
      earnBahtPerPoint: Value(rules.earnBahtPerPoint),
      redeemBahtPerPoint: Value(rules.redeemBahtPerPoint),
      customerGroup: Value(attached?.customerGroup),
      promoDiscount: Value(promo.promoDiscountBaht),
      appliedPromotionsJson: Value(
        jsonEncode(promo.applied.map((item) => item.toJson()).toList()),
      ),
      subtotalAmount: Value(subtotal),
      lineManualDiscount: Value(manual.lineDiscountBaht),
      billManualDiscount: Value(manual.billDiscountBaht),
      manualDiscount: Value(manual.totalBaht),
      billManualDiscountReason: Value(manualDiscount.billReason),
      manualDiscountApprovedByUid: Value(manualDiscount.approvedByUid),
      manualDiscountApprovedByName: Value(manualDiscount.approvedByName),
      couponCode: Value(coupon.isApplied ? coupon.code : null),
      couponCampaignId: Value(coupon.isApplied ? coupon.campaignId : null),
      couponName: Value(coupon.isApplied ? coupon.name : null),
      couponDiscount: Value(coupon.discountBaht),
      laundryJson: Value(jsonEncode(laundryLines)),
      createdAt: now,
    );

    final saleItems = <db.SaleItemsCompanion>[
      for (final item in items) ...[
        if (item.paidQuantity > 0)
          db.SaleItemsCompanion.insert(
            id: _uuid.v4(),
            saleId: resolvedSaleId,
            productId: Value(item.productId),
            productName: item.productName,
            barcode: Value(item.barcode),
            unitPrice: item.unitPrice,
            quantity: item.paidQuantity,
            subtotal: item.subtotal,
            manualDiscount: Value(lineDiscountByProduct[item.productId] ?? 0),
            manualDiscountReason: Value(item.manualDiscountReason),
            manualDiscountKind: Value(item.manualDiscountKind.storageValue),
            manualDiscountValue: Value(item.manualDiscountValue),
          ),
        if (item.laundryFreeQuantity > 0)
          db.SaleItemsCompanion.insert(
            id: _uuid.v4(),
            saleId: resolvedSaleId,
            productId: Value(item.productId),
            productName: '${item.productName} (ฟรี)',
            barcode: Value(item.barcode),
            unitPrice: 0,
            quantity: item.laundryFreeQuantity,
            subtotal: 0,
          ),
      ],
    ];

    final stockMovements = <db.StockMovementsCompanion>[];
    for (final item in items) {
      final product = await _productDao.findById(item.productId);
      if (product == null) {
        continue;
      }

      if (product.tracksExpiry) {
        final batchMovements = await _batchDao.deductFifoMovements(
          productId: item.productId,
          quantity: item.quantity,
          referenceType: 'sale',
          referenceId: resolvedSaleId,
          createdAt: now,
          allowNegative: true,
        );
        stockMovements.addAll(batchMovements);
      } else {
        final locationMovements = await _stockByLocationDao.deductFromLocations(
          productId: item.productId,
          quantity: item.quantity,
          primaryLocationId: product.primaryLocationId,
          referenceType: 'sale',
          referenceId: resolvedSaleId,
          createdAt: now,
          allowNegative: true,
        );
        stockMovements.addAll(locationMovements);
      }
    }

    final outboxEntry = db.SyncOutboxCompanion.insert(
      id: _uuid.v4(),
      entityType: 'sale',
      entityId: resolvedSaleId,
      payload: jsonEncode({
        'saleId': resolvedSaleId,
        'totalAmount': totalAmount,
        'cashReceived': amountReceived,
        'changeAmount': changeAmount,
        'paymentMethod': paymentMethod.name,
        'itemCount': items.length,
        'customerId': attached?.id,
        'promoDiscount': promo.promoDiscountBaht,
        'couponDiscount': coupon.discountBaht,
        'manualDiscount': manual.totalBaht,
        'pointsDiscount': pointsDiscount,
        'createdAt': now.toIso8601String(),
      }),
      createdAt: now,
    );

    await _saleDao.completeSale(
      sale: sale,
      items: saleItems,
      stockMovementEntries: stockMovements,
      outboxEntry: outboxEntry,
    );

    if (coupon.isApplied && attached != null) {
      final campaign = await _couponDao.findCampaign(coupon.campaignId);
      await _couponDao.markUsed(
        code: coupon.code,
        saleId: resolvedSaleId,
        usedAt: now,
        unique: campaign?.codeMode == 'unique',
      );
      final redemptionId = _uuid.v4();
      await _couponDao.insertRedemption(
        db.CouponRedemptionsCompanion.insert(
          id: redemptionId,
          campaignId: coupon.campaignId,
          code: coupon.code,
          customerId: attached.id,
          saleId: resolvedSaleId,
          discountSatang: coupon.discountSatang,
          kind: 'redeem',
          createdAt: now,
        ),
      );
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'coupon',
        entityId: coupon.code,
        payload: jsonEncode({'code': coupon.code}),
      );
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'coupon_redemption',
        entityId: redemptionId,
        payload: jsonEncode({'id': redemptionId}),
      );
    }

    if (attached != null) {
      final delta = pointsEarned - pointsRedeemed;
      final nextBalance = (attached.pointsBalance + delta).clamp(0, 1 << 30);
      await _customerDao.updatePointsBalance(attached.id, nextBalance);
      if (delta != 0) {
        await _syncOutboxDao.enqueueUpsert(
          id: _uuid.v4(),
          entityType: 'customer_points',
          entityId: attached.id,
          payload: jsonEncode({
            'customerId': attached.id,
            'delta': delta,
            'saleId': resolvedSaleId,
            'reason': delta >= 0 ? 'sale_earn' : 'sale_redeem',
          }),
        );
      }
    }

    for (final item in items) {
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'product_stock',
        entityId: item.productId,
        payload: jsonEncode({'productId': item.productId}),
      );
    }

    for (final movement in stockMovements) {
      final batchId = movement.batchId.value;
      if (batchId != null) {
        await _syncOutboxDao.enqueueUpsert(
          id: _uuid.v4(),
          entityType: 'product_batch',
          entityId: batchId,
          payload: jsonEncode({'batchId': batchId}),
        );
        continue;
      }

      final locationId = movement.locationId.value;
      if (locationId == null) {
        continue;
      }
      final stockRow = await _stockByLocationDao.findByProductAndLocation(
        productId: movement.productId.value,
        locationId: locationId,
      );
      if (stockRow == null) {
        continue;
      }
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'product_stock_by_location',
        entityId: stockRow.id,
        payload: jsonEncode({'rowId': stockRow.id}),
      );
    }

    final cashier =
        _cloudAccountService.currentAccount ??
        await _cloudAccountService.restoreSession();

    return CompletedSaleEntity(
      saleId: resolvedSaleId,
      totalAmount: totalAmount,
      cashReceived: amountReceived,
      changeAmount: changeAmount,
      paymentMethod: paymentMethod,
      createdAt: now,
      items: [
        for (final item in items) ...[
          if (item.paidQuantity > 0)
            SaleReceiptItemEntity(
              productName: item.productName,
              barcode: item.barcode,
              unit: item.unit,
              unitPrice: item.unitPrice,
              quantity: item.paidQuantity,
              subtotal: item.subtotal,
              manualDiscount: lineDiscountByProduct[item.productId] ?? 0,
              manualDiscountReason: item.manualDiscountReason,
            ),
          if (item.laundryFreeQuantity > 0)
            SaleReceiptItemEntity(
              productName: '${item.productName} (ฟรี)',
              barcode: item.barcode,
              unit: item.unit,
              unitPrice: 0,
              quantity: item.laundryFreeQuantity,
              subtotal: 0,
            ),
        ],
      ],
      subtotalAmount: subtotal,
      promoDiscount: promo.promoDiscountBaht,
      couponDiscount: coupon.discountBaht,
      couponCode: coupon.isApplied ? coupon.code : null,
      couponName: coupon.isApplied ? coupon.name : null,
      pointsDiscount: pointsDiscount,
      appliedPromotions: promo.applied,
      lineManualDiscount: manual.lineDiscountBaht,
      billManualDiscount: manual.billDiscountBaht,
      manualDiscount: manual.totalBaht,
      billManualDiscountReason: manualDiscount.billReason,
      manualDiscountApprovedByName: manualDiscount.approvedByName,
      cashierName: cashier?.displayName.trim() ?? '',
      customerCode: attached?.code,
      customerName: attached?.name,
      laundrySummary: laundrySummary,
    );
  }

  @override
  Future<List<SaleSummaryEntity>> getRecentSales({int limit = 50}) async {
    final sales = await _saleDao.getRecent(limit: limit);
    final summaries = <SaleSummaryEntity>[];

    for (final sale in sales) {
      final items = await _saleDao.getItemsForSale(sale.id);
      summaries.add(
        SaleSummaryEntity(
          id: sale.id,
          totalAmount: sale.totalAmount,
          status: sale.status,
          createdAt: sale.createdAt,
          itemCount: items.length,
          paymentMethod: PaymentMethod.fromStorage(sale.paymentMethod),
        ),
      );
    }

    return summaries;
  }

  @override
  Future<void> voidSale(String saleId) async {
    final sale = await _saleDao.findById(saleId);
    if (sale == null) {
      throw const UnknownException(message: 'ไม่พบบิล');
    }
    if (sale.status != 'completed') {
      throw const UnknownException(message: 'บิลนี้ถูกยกเลิกแล้ว');
    }

    final items = await _saleDao.getItemsForSale(saleId);
    final now = DateTime.now();
    final outboxEntry = db.SyncOutboxCompanion.insert(
      id: _uuid.v4(),
      entityType: 'sale_void',
      entityId: saleId,
      payload: jsonEncode({
        'saleId': saleId,
        'voidedAt': now.toIso8601String(),
      }),
      createdAt: now,
    );

    await _saleDao.voidSale(saleId: saleId, outboxEntry: outboxEntry);

    await _restoreCoupon(sale, now);
    await _voidReceiptCoupon(sale, now);

    final customerId = sale.customerId;
    if (customerId != null && customerId.isNotEmpty) {
      final delta = calculateVoidPointsDelta(
        pointsEarned: sale.pointsEarned,
        pointsRedeemed: sale.pointsRedeemed,
      );
      if (delta != 0) {
        final customer = await _customerDao.findById(customerId);
        if (customer != null) {
          final nextBalance = (customer.pointsBalance + delta).clamp(
            0,
            1 << 30,
          );
          await _customerDao.updatePointsBalance(customerId, nextBalance);
          await _syncOutboxDao.enqueueUpsert(
            id: _uuid.v4(),
            entityType: 'customer_points',
            entityId: customerId,
            payload: jsonEncode({
              'customerId': customerId,
              'delta': delta,
              'saleId': saleId,
              'reason': 'sale_void',
            }),
          );
        }
      }
    }

    for (final item in items) {
      final productId = item.productId;
      if (productId == null || productId.isEmpty) {
        continue;
      }
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'product_stock',
        entityId: productId,
        payload: jsonEncode({'productId': productId}),
      );
    }

    final originalMovements = await _saleDao.getSaleStockMovements(saleId);
    for (final movement in originalMovements) {
      final batchId = movement.batchId;
      if (batchId != null) {
        await _syncOutboxDao.enqueueUpsert(
          id: _uuid.v4(),
          entityType: 'product_batch',
          entityId: batchId,
          payload: jsonEncode({'batchId': batchId}),
        );
        continue;
      }
      final locationId = movement.locationId;
      if (locationId == null) {
        continue;
      }
      final stockRow = await _stockByLocationDao.findByProductAndLocation(
        productId: movement.productId,
        locationId: locationId,
      );
      if (stockRow == null) {
        continue;
      }
      await _syncOutboxDao.enqueueUpsert(
        id: _uuid.v4(),
        entityType: 'product_stock_by_location',
        entityId: stockRow.id,
        payload: jsonEncode({'rowId': stockRow.id}),
      );
    }
  }

  @override
  Future<void> attachReceiptCoupon({
    required String saleId,
    required String code,
  }) async {
    await _saleDao.attachReceiptCouponCode(saleId: saleId, code: code);
    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'sale',
      entityId: saleId,
      payload: jsonEncode({'saleId': saleId, 'receiptCouponCode': code}),
    );
    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'coupon',
      entityId: code,
      payload: jsonEncode({'code': code}),
    );
  }

  Future<void> _voidReceiptCoupon(db.Sale sale, DateTime now) async {
    final code = sale.receiptCouponCode;
    if (code == null || code.isEmpty) return;
    await _couponDao.voidUnused(code: code, voidedAt: now);
    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'coupon',
      entityId: code,
      payload: jsonEncode({'code': code}),
    );
  }

  Future<void> _restoreCoupon(db.Sale sale, DateTime now) async {
    final code = sale.couponCode;
    if (code == null || code.isEmpty) return;
    if (await _couponDao.hasRestoreForSale(sale.id)) return;
    final campaign = sale.couponCampaignId == null
        ? null
        : await _couponDao.findCampaign(sale.couponCampaignId!);
    await _couponDao.restoreUse(
      code: code,
      restoredAt: now,
      unique: campaign?.codeMode == 'unique',
    );
    final redemptionId = _uuid.v4();
    await _couponDao.insertRedemption(
      db.CouponRedemptionsCompanion.insert(
        id: redemptionId,
        campaignId: sale.couponCampaignId ?? '',
        code: code,
        customerId: sale.customerId ?? '',
        saleId: sale.id,
        discountSatang: bahtToSatang(sale.couponDiscount),
        kind: 'restore',
        createdAt: now,
      ),
    );
    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'coupon',
      entityId: code,
      payload: jsonEncode({'code': code}),
    );
    await _syncOutboxDao.enqueueUpsert(
      id: _uuid.v4(),
      entityType: 'coupon_redemption',
      entityId: redemptionId,
      payload: jsonEncode({'id': redemptionId}),
    );
  }
}
