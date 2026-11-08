import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../bloc/location_count/location_count_bloc.dart';
import '../bloc/location_count/location_count_event.dart';
import '../bloc/location_count/location_count_state.dart';
import '../../domain/entities/location_count_item_entity.dart';
import '../../domain/entities/location_count_session_entity.dart';
import '../../../presentation/widgets/inventory_scan_field.dart';

class LocationCountPage extends StatefulWidget {
  const LocationCountPage({super.key, required this.locationId});

  final String locationId;

  @override
  State<LocationCountPage> createState() => _LocationCountPageState();
}

class _LocationCountPageState extends State<LocationCountPage> {
  final _scanController = TextEditingController();
  final _scanFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scanFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _scanController.dispose();
    _scanFocusNode.dispose();
    super.dispose();
  }

  void _refocusScan() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _scanFocusNode.requestFocus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<LocationCountBloc>()
        ..add(LocationCountStarted(widget.locationId)),
      child: BlocConsumer<LocationCountBloc, LocationCountState>(
        listenWhen: (previous, current) =>
            current is LocationCountReady && current.message != null ||
            current is LocationCountSubmitSuccess ||
            current is LocationCountFailure,
        listener: (context, state) {
          if (state is LocationCountReady && state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message!)),
            );
            _refocusScan();
          } else if (state is LocationCountSubmitSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            context.pop();
          } else if (state is LocationCountFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) => switch (state) {
          LocationCountInitial() ||
          LocationCountLoading() =>
            const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          LocationCountFailure(:final message) => Scaffold(
              appBar: AppBar(title: const Text('นับสต็อก')),
              body: Center(child: Text(message)),
            ),
          LocationCountReady(:final session, :final highlightedProductId,
              :final isSubmitting) =>
            _LocationCountView(
              session: session,
              highlightedProductId: highlightedProductId,
              isSubmitting: isSubmitting,
              scanController: _scanController,
              scanFocusNode: _scanFocusNode,
              onScanSubmitted: (value) {
                context.read<LocationCountBloc>().add(
                      LocationCountScanSubmitted(value),
                    );
                _scanController.clear();
                _refocusScan();
              },
              onManualEdit: (productId, qty) {
                context.read<LocationCountBloc>().add(
                      LocationCountItemManualEdit(
                        productId: productId,
                        countedQty: qty,
                      ),
                    );
                _refocusScan();
              },
              onSubmit: () => context.read<LocationCountBloc>().add(
                    const LocationCountSubmitRequested(),
                  ),
            ),
          LocationCountSubmitSuccess() => const SizedBox.shrink(),
        },
      ),
    );
  }
}

class _LocationCountView extends StatelessWidget {
  const _LocationCountView({
    required this.session,
    required this.highlightedProductId,
    required this.isSubmitting,
    required this.scanController,
    required this.scanFocusNode,
    required this.onScanSubmitted,
    required this.onManualEdit,
    required this.onSubmit,
  });

  final LocationCountSessionEntity session;
  final String? highlightedProductId;
  final bool isSubmitting;
  final TextEditingController scanController;
  final FocusNode scanFocusNode;
  final ValueChanged<String> onScanSubmitted;
  final void Function(String productId, int qty) onManualEdit;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('นับสต็อก'),
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            final scanPanel = _ScanPanel(
              session: session,
              scanController: scanController,
              scanFocusNode: scanFocusNode,
              isSubmitting: isSubmitting,
              onScanSubmitted: onScanSubmitted,
              onSubmit: onSubmit,
            );
            final listPanel = _ItemListPanel(
              items: session.items,
              highlightedProductId: highlightedProductId,
              onManualEdit: onManualEdit,
            );

            if (isWide) {
              return Padding(
                padding: EdgeInsets.all(AppSpacing.xl.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 320, child: scanPanel),
                    SizedBox(width: AppSpacing.lg.w),
                    Expanded(child: listPanel),
                  ],
                ),
              );
            }

            return Padding(
              padding: EdgeInsets.all(AppSpacing.xl.w),
              child: Column(
                children: [
                  scanPanel,
                  SizedBox(height: AppSpacing.lg.h),
                  Expanded(child: listPanel),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ScanPanel extends StatelessWidget {
  const _ScanPanel({
    required this.session,
    required this.scanController,
    required this.scanFocusNode,
    required this.isSubmitting,
    required this.onScanSubmitted,
    required this.onSubmit,
  });

  final LocationCountSessionEntity session;
  final TextEditingController scanController;
  final FocusNode scanFocusNode;
  final bool isSubmitting;
  final ValueChanged<String> onScanSubmitted;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InventoryScanField(
            controller: scanController,
            focusNode: scanFocusNode,
            label: 'สแกนสินค้า',
            hintText: 'บาร์โค้ด / SKU (+1 ต่อครั้ง)',
            onSubmitted: onScanSubmitted,
          ),
          SizedBox(height: AppSpacing.md.h),
          Text(session.displayLabel, style: AppTypography.headingH3),
          SizedBox(height: AppSpacing.xs.h),
          Text(
            'SKU ${session.totalSkus} · นับแล้ว ${session.countedSkus}/${session.totalSkus}'
            '${session.differenceCount > 0 ? ' · ต่าง ${session.differenceCount}' : ''}',
            style: AppTypography.bodyS.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSpacing.lg.h),
          CommonButton(
            label: isSubmitting ? 'กำลังบันทึก...' : 'ยืนยันการนับ',
            onPressed: isSubmitting ? null : onSubmit,
          ),
        ],
      ),
    );
  }
}

class _ItemListPanel extends StatelessWidget {
  const _ItemListPanel({
    required this.items,
    required this.highlightedProductId,
    required this.onManualEdit,
  });

  final List<LocationCountItemEntity> items;
  final String? highlightedProductId;
  final void Function(String productId, int qty) onManualEdit;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('ไม่มีสินค้าในตำแหน่งนี้'));
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(height: AppSpacing.sm.h),
      itemBuilder: (context, index) {
        final item = items[index];
        return _CountItemRow(
          item: item,
          isHighlighted: item.productId == highlightedProductId,
          onManualEdit: () => _showManualEditDialog(context, item),
        );
      },
    );
  }

  Future<void> _showManualEditDialog(
    BuildContext context,
    LocationCountItemEntity item,
  ) async {
    final controller = TextEditingController(text: '${item.countedQty}');
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(item.name),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'จำนวนที่นับได้',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              Navigator.of(dialogContext).pop(parsed);
            },
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );

    if (result != null && result >= 0) {
      onManualEdit(item.productId, result);
    }
  }
}

class _CountItemRow extends StatelessWidget {
  const _CountItemRow({
    required this.item,
    required this.isHighlighted,
    required this.onManualEdit,
  });

  final LocationCountItemEntity item;
  final bool isHighlighted;
  final VoidCallback onManualEdit;

  @override
  Widget build(BuildContext context) {
    final hasDiff = item.hasDifference;
    return CommonCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: AppTypography.headingH3),
                if (item.barcode != null)
                  Text(
                    item.barcode!,
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'คาด ${item.expectedQty}',
                style: AppTypography.bodyS.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                'นับ ${item.countedQty}',
                style: AppTypography.headingH3.copyWith(
                  color: hasDiff
                      ? AppColors.warningDark
                      : isHighlighted
                          ? AppColors.primary
                          : null,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: onManualEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
    );
  }
}
