import 'package:app_design_system/app_design_system.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import '../../domain/entities/inventory_product_entity.dart';
import '../../domain/entities/storage_location_entity.dart';
import '../../domain/entities/stock_adjustment_type.dart';
import '../../domain/usecases/storage_location_usecases.dart';
import '../bloc/inventory/inventory_bloc.dart';
import '../bloc/inventory/inventory_event.dart';
import '../bloc/inventory/inventory_state.dart';

class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GetIt.I<InventoryBloc>()..add(const InventoryStarted()),
      child: const _InventoryView(),
    );
  }
}

class _InventoryView extends StatelessWidget {
  const _InventoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('สินค้า'),
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BlocConsumer<InventoryBloc, InventoryState>(
                  listener: (context, state) {
                    if (state is InventoryReady && state.message != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.message!)),
                      );
                    }
                  },
                  builder: (context, state) => switch (state) {
                    InventoryInitial() => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    InventoryFailure(:final message) => Center(
                        child: Text(message),
                      ),
                    InventoryReady(:final products, :final adjustingProductId) =>
                      products.isEmpty
                          ? const Center(child: Text('ไม่มีสินค้า'))
                          : ListView.separated(
                              itemCount: products.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: AppSpacing.sm.h),
                              itemBuilder: (context, index) {
                                final product = products[index];
                                return _InventoryProductCard(
                                  product: product,
                                  isAdjusting:
                                      adjustingProductId == product.id,
                                  onAction: (type) => _showAdjustDialog(
                                    context,
                                    product: product,
                                    type: type,
                                  ),
                                );
                              },
                            ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAdjustDialog(
    BuildContext context, {
    required InventoryProductEntity product,
    required StockAdjustmentType type,
  }) async {
    final controller = TextEditingController(
      text: type == StockAdjustmentType.count ? '${product.stock}' : '',
    );
    final noteController = TextEditingController();
    DateTime? selectedExpiryDate;
    String? selectedLocationId;
    final locations =
        await GetIt.I<GetActiveStorageLocationsUseCase>().call();
    if (!context.mounted) {
      return;
    }
    if (locations.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ยังไม่มีตำแหน่งจัดเก็บ — กรุณาเพิ่มตำแหน่งก่อน'),
        ),
      );
      return;
    }
    selectedLocationId = _defaultLocationId(product, locations);

    final title = switch (type) {
      StockAdjustmentType.receive => 'รับสินค้าเข้า',
      StockAdjustmentType.adjust => 'ปรับยอด (+/-)',
      StockAdjustmentType.count => 'นับสต็อก',
    };
    final hint = switch (type) {
      StockAdjustmentType.receive => 'จำนวนที่รับเข้า',
      StockAdjustmentType.adjust => 'จำนวนที่ปรับ (+ เพิ่ม / - ลด)',
      StockAdjustmentType.count => 'จำนวนที่นับได้จริง',
    };

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('$title — ${product.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('สต็อกปัจจุบัน: ${product.stock}'),
              if (product.tracksExpiry) ...[
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  'สินค้านี้ติดตามวันหมดอายุ',
                  style: AppTypography.captionM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
              SizedBox(height: AppSpacing.md.h),
              TextField(
                controller: controller,
                keyboardType: TextInputType.numberWithOptions(
                  signed: type == StockAdjustmentType.adjust,
                ),
                decoration: InputDecoration(labelText: hint),
                autofocus: true,
              ),
              SizedBox(height: AppSpacing.sm.h),
              TextField(
                controller: noteController,
                decoration:
                    const InputDecoration(labelText: 'หมายเหตุ (ไม่บังคับ)'),
              ),
              SizedBox(height: AppSpacing.sm.h),
              DropdownButtonFormField<String>(
                value: selectedLocationId,
                decoration: const InputDecoration(labelText: 'ตำแหน่งจัดเก็บ'),
                items: locations
                    .map(
                      (location) => DropdownMenuItem(
                        value: location.id,
                        child: Text(location.displayLabel),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setDialogState(() => selectedLocationId = value),
              ),
              if (product.tracksExpiry) ...[
                SizedBox(height: AppSpacing.sm.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: dialogContext,
                        initialDate:
                            DateTime.now().add(const Duration(days: 7)),
                        firstDate: DateTime.now(),
                        lastDate:
                            DateTime.now().add(const Duration(days: 3650)),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedExpiryDate = picked;
                        });
                      }
                    },
                    icon: const Icon(Icons.event_outlined),
                    label: Text(
                      selectedExpiryDate == null
                          ? 'เลือกวันหมดอายุ (เมื่อเพิ่มสต็อก)'
                          : selectedExpiryDate!.toThaiFullDate(),
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('ยกเลิก'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('บันทึก'),
            ),
          ],
        ),
      ),
    );

    if (submitted != true || !context.mounted) {
      return;
    }

    final value = int.tryParse(controller.text.trim());
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกตัวเลข')),
      );
      return;
    }

    final requiresExpiry = product.tracksExpiry &&
        (type == StockAdjustmentType.receive ||
            (type == StockAdjustmentType.adjust && value > 0) ||
            (type == StockAdjustmentType.count && value > product.stock));
    if (requiresExpiry && selectedExpiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณาเลือกวันหมดอายุ')),
      );
      return;
    }

    context.read<InventoryBloc>().add(
          InventoryStockAdjustRequested(
            productId: product.id,
            type: type.name,
            value: value,
            note: noteController.text.trim().isEmpty
                ? null
                : noteController.text.trim(),
            expiryDate: selectedExpiryDate,
            locationId: selectedLocationId,
          ),
        );
  }

  String? _defaultLocationId(
    InventoryProductEntity product,
    List<StorageLocationEntity> locations,
  ) {
    if (product.primaryLocationCode != null) {
      final match = locations.where(
        (location) => location.code == product.primaryLocationCode,
      );
      if (match.isNotEmpty) {
        return match.first.id;
      }
    }
    return locations.first.id;
  }
}

class _InventoryProductCard extends StatelessWidget {
  const _InventoryProductCard({
    required this.product,
    required this.isAdjusting,
    required this.onAction,
  });

  final InventoryProductEntity product;
  final bool isAdjusting;
  final ValueChanged<StockAdjustmentType> onAction;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppTypography.headingH3),
                if (product.categoryName != null)
                  Text(
                    product.categoryName!,
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                SizedBox(height: AppSpacing.xs.h),
                Text(
                  'สต็อก ${product.stock} ชิ้น'
                  '${product.isLowStock ? ' · ใกล้หมด' : ''}'
                  '${product.hasExpiryWarning ? ' · ตรวจอายุ' : ''}',
                  style: AppTypography.bodyM.copyWith(
                    color: product.isLowStock || product.hasExpiryWarning
                        ? AppColors.warningDark
                        : AppColors.onSurface,
                  ),
                ),
                if (product.primaryLocationCode != null)
                  Text(
                    'ตำแหน่งหลัก: ${product.primaryLocationCode}',
                    style: AppTypography.captionM.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                if (product.nearestExpiryDate != null)
                  Text(
                    'หมดอายุเร็วสุด: ${product.nearestExpiryDate!.toThaiFullDate()}',
                    style: AppTypography.captionM.copyWith(
                      color: product.hasExpiryWarning
                          ? AppColors.warningDark
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (isAdjusting)
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else ...[
            CommonButton(
              label: 'รับเข้า',
              expand: false,
              variant: CommonButtonVariant.secondary,
              onPressed: () => onAction(StockAdjustmentType.receive),
            ),
            SizedBox(width: AppSpacing.sm.w),
            CommonButton(
              label: 'ปรับยอด',
              expand: false,
              variant: CommonButtonVariant.secondary,
              onPressed: () => onAction(StockAdjustmentType.adjust),
            ),
            SizedBox(width: AppSpacing.sm.w),
            CommonButton(
              label: 'นับสต็อก',
              expand: false,
              onPressed: () => onAction(StockAdjustmentType.count),
            ),
          ],
        ],
      ),
    );
  }
}
