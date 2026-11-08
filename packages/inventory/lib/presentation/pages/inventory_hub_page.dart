import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/inventory_routes.dart';

class InventoryHubPage extends StatelessWidget {
  const InventoryHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('คลังสินค้า', style: AppTypography.displayTitle),
              SizedBox(height: AppSpacing.sm.h),
              Text(
                'เลือกงานที่ต้องการทำ',
                style: AppTypography.bodyM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppSpacing.xl.h),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 600;
                    const cards = [
                      _HubCardData(
                        title: 'สินค้า',
                        description: 'รับเข้า · ปรับยอด · นับสต็อกต่อ SKU',
                        icon: Icons.inventory_2_outlined,
                        route: InventoryRoutes.products,
                      ),
                      _HubCardData(
                        title: 'ตำแหน่ง',
                        description: 'จัดการตำแหน่งจัดเก็บ · พิมพ์ป้าย QR',
                        icon: Icons.place_outlined,
                        route: InventoryRoutes.storageLocations,
                      ),
                      _HubCardData(
                        title: 'นับสต็อก',
                        description: 'สแกน QR ตำแหน่ง · นับด้วย handheld',
                        icon: Icons.qr_code_scanner_outlined,
                        route: InventoryRoutes.locationCount,
                      ),
                      _HubCardData(
                        title: 'แจ้งเตือน',
                        description: 'สต็อกใกล้หมด · ล็อตใกล้หมดอายุ',
                        icon: Icons.notifications_active_outlined,
                        route: InventoryRoutes.stockAlerts,
                      ),
                    ];

                    if (isWide) {
                      return GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: AppSpacing.lg.w,
                        mainAxisSpacing: AppSpacing.lg.h,
                        childAspectRatio: 1.6,
                        children: [
                          for (final card in cards) _HubCard(data: card),
                        ],
                      );
                    }

                    return ListView.separated(
                      itemCount: cards.length,
                      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md.h),
                      itemBuilder: (context, index) => _HubCard(data: cards[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HubCardData {
  const _HubCardData({
    required this.title,
    required this.description,
    required this.icon,
    required this.route,
  });

  final String title;
  final String description;
  final IconData icon;
  final String route;
}

class _HubCard extends StatelessWidget {
  const _HubCard({required this.data});

  final _HubCardData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        onTap: () => context.push(data.route),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(data.icon, size: 32, color: AppColors.primary),
              SizedBox(height: AppSpacing.md.h),
              Text(data.title, style: AppTypography.headingH3),
              SizedBox(height: AppSpacing.xs.h),
              Text(
                data.description,
                style: AppTypography.bodyM.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
