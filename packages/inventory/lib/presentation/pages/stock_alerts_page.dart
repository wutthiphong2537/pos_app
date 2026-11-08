import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:products/products.dart';

import '../../core/router/inventory_routes.dart';
import '../../domain/entities/inventory_product_entity.dart';
import '../bloc/stock_alerts/stock_alerts_bloc.dart';
import '../bloc/stock_alerts/stock_alerts_event.dart';
import '../bloc/stock_alerts/stock_alerts_state.dart';

class StockAlertsPage extends StatelessWidget {
  const StockAlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GetIt.I<StockAlertsBloc>()..add(const StockAlertsStarted()),
      child: const _StockAlertsView(),
    );
  }
}

class _StockAlertsView extends StatelessWidget {
  const _StockAlertsView();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          title: Text('แจ้งเตือนสต็อก', style: AppTypography.headingH4),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'ใกล้หมด'),
              Tab(text: 'หมดอายุ'),
            ],
          ),
        ),
        body: BlocBuilder<StockAlertsBloc, StockAlertsState>(
          builder: (context, state) => switch (state) {
            StockAlertsInitial() => const Center(
                child: CircularProgressIndicator(),
              ),
            StockAlertsFailure(:final message) => Center(
                child: Text(
                  message,
                  style: AppTypography.bodyM.copyWith(color: AppColors.error),
                ),
              ),
            StockAlertsReady(:final snapshot) => TabBarView(
                children: [
                  _AlertList(
                    products: snapshot.lowStock,
                    emptyLabel: 'ไม่มีสินค้าใกล้หมด',
                    kind: _AlertKind.lowStock,
                  ),
                  _AlertList(
                    products: snapshot.expiryAlerts,
                    emptyLabel: 'ไม่มีสินค้าใกล้หมดอายุ',
                    kind: _AlertKind.expiry,
                  ),
                ],
              ),
          },
        ),
      ),
    );
  }
}

enum _AlertKind { lowStock, expiry }

class _AlertList extends StatelessWidget {
  const _AlertList({
    required this.products,
    required this.emptyLabel,
    required this.kind,
  });

  final List<InventoryProductEntity> products;
  final String emptyLabel;
  final _AlertKind kind;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Center(
        child: Text(
          emptyLabel,
          style: AppTypography.bodyM.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(AppSpacing.xl.w),
      itemCount: products.length,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md.h),
      itemBuilder: (context, index) => _AlertCard(
        product: products[index],
        kind: kind,
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.product,
    required this.kind,
  });

  final InventoryProductEntity product;
  final _AlertKind kind;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      child: InkWell(
        onTap: () => context.push(InventoryRoutes.products),
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: AppTypography.headingH4),
                  if (product.barcode != null && product.barcode!.isNotEmpty)
                    Text(
                      product.barcode!,
                      style: AppTypography.captionM.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  SizedBox(height: AppSpacing.xs.h),
                  Text(
                    _subtitle,
                    style: AppTypography.bodyM.copyWith(color: _accent),
                  ),
                  if (product.primaryLocationCode != null)
                    Text(
                      'ตำแหน่งหลัก: ${product.primaryLocationCode}',
                      style: AppTypography.captionM.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  Color get _accent {
    if (kind == _AlertKind.lowStock) {
      return product.stock <= 0 ? AppColors.error : AppColors.warningDark;
    }
    return product.expiryStatus == ProductExpiryStatus.expired
        ? AppColors.error
        : AppColors.warningDark;
  }

  String get _subtitle {
    if (kind == _AlertKind.lowStock) {
      return product.stock <= 0
          ? 'หมดสต็อก'
          : 'เหลือ ${product.stock} ชิ้น (เกณฑ์ ${product.minStock})';
    }
    final date = product.nearestExpiryDate;
    final dateLabel = date == null ? '-' : date.toThaiFullDate();
    if (product.expiryStatus == ProductExpiryStatus.expired) {
      return 'หมดอายุแล้ว · $dateLabel';
    }
    return 'ใกล้หมดอายุ · $dateLabel';
  }
}
