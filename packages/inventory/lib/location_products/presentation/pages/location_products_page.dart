import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../presentation/widgets/inventory_scan_field.dart';
import '../../domain/entities/location_assigned_product_entity.dart';
import '../bloc/location_products/location_products_bloc.dart';
import '../bloc/location_products/location_products_event.dart';
import '../bloc/location_products/location_products_state.dart';

class LocationProductsPage extends StatefulWidget {
  const LocationProductsPage({super.key, required this.locationId});

  final String locationId;

  @override
  State<LocationProductsPage> createState() => _LocationProductsPageState();
}

class _LocationProductsPageState extends State<LocationProductsPage> {
  final _scanController = TextEditingController();
  final _scanFocusNode = FocusNode();
  bool _isManager = false;

  @override
  void initState() {
    super.initState();
    _loadAccess();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scanFocusNode.requestFocus();
    });
  }

  Future<void> _loadAccess() async {
    final session = await GetIt.I<GetStaffSessionUseCase>().call();
    if (!mounted) {
      return;
    }
    setState(() {
      _isManager =
          session != null && StaffPermissions.isManager(session.role);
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
      create: (_) => GetIt.I<LocationProductsBloc>()
        ..add(LocationProductsStarted(widget.locationId)),
      child: BlocConsumer<LocationProductsBloc, LocationProductsState>(
        listenWhen: (previous, current) =>
            current is LocationProductsReady && current.message != null,
        listener: (context, state) {
          if (state is LocationProductsReady && state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message!)),
            );
            _refocusScan();
          }
        },
        builder: (context, state) => switch (state) {
          LocationProductsInitial() ||
          LocationProductsLoading() =>
            const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          LocationProductsFailure(:final message) => Scaffold(
              appBar: AppBar(title: const Text('สินค้าในตำแหน่ง')),
              body: Center(child: Text(message)),
            ),
          LocationProductsReady(
            :final locationLabel,
            :final products,
            :final isBusy,
          ) =>
            Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                title: Text(locationLabel),
                backgroundColor: AppColors.background,
              ),
              body: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.xl.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isManager) ...[
                        InventoryScanField(
                          controller: _scanController,
                          focusNode: _scanFocusNode,
                          label: 'ค้นหา / สแกน',
                          hintText: 'บาร์โค้ด / SKU / ชื่อ',
                          onSubmitted: (value) {
                            context.read<LocationProductsBloc>().add(
                                  LocationProductsScanSubmitted(value),
                                );
                            _scanController.clear();
                            _refocusScan();
                          },
                        ),
                        SizedBox(height: AppSpacing.lg.h),
                      ],
                      Text(
                        'สินค้าที่ผูก ${products.length} รายการ',
                        style: AppTypography.headingH3,
                      ),
                      SizedBox(height: AppSpacing.md.h),
                      Expanded(
                        child: products.isEmpty
                            ? const Center(
                                child: Text('ยังไม่มีสินค้าในตำแหน่งนี้'),
                              )
                            : ListView.separated(
                                itemCount: products.length,
                                separatorBuilder: (_, _) =>
                                    SizedBox(height: AppSpacing.sm.h),
                                itemBuilder: (context, index) {
                                  final product = products[index];
                                  return _AssignedProductCard(
                                    product: product,
                                    isManager: _isManager,
                                    enabled: !isBusy,
                                    onRemove: () => context
                                        .read<LocationProductsBloc>()
                                        .add(
                                          LocationProductsRemoveRequested(
                                            product.productId,
                                          ),
                                        ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        },
      ),
    );
  }
}

class _AssignedProductCard extends StatelessWidget {
  const _AssignedProductCard({
    required this.product,
    required this.isManager,
    required this.enabled,
    required this.onRemove,
  });

  final LocationAssignedProductEntity product;
  final bool isManager;
  final bool enabled;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: AppTypography.headingH3,
                      ),
                    ),
                    if (product.isPrimary) ...[
                      SizedBox(width: AppSpacing.sm.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.highlightLightest,
                          borderRadius: BorderRadius.circular(AppRadius.sm.r),
                        ),
                        child: Text(
                          'หลัก',
                          style: AppTypography.captionM.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (product.identifierLabel != null)
                  Text(
                    product.identifierLabel!,
                    style: AppTypography.bodyS.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (isManager)
            IconButton(
              onPressed: enabled ? onRemove : null,
              icon: const Icon(Icons.link_off_outlined),
              tooltip: 'ถอดออกจากตำแหน่ง',
            ),
        ],
      ),
    );
  }
}
