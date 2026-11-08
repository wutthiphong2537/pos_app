import 'package:app_design_system/app_design_system.dart';
import 'package:app_session/app_session.dart';
import 'package:common/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/inventory_routes.dart';
import '../../domain/entities/storage_location_entity.dart';
import '../../location_labels/domain/usecases/generate_location_labels_pdf_usecase.dart';
import '../bloc/storage_location_list/storage_location_list_bloc.dart';
import '../bloc/storage_location_list/storage_location_list_event.dart';
import '../bloc/storage_location_list/storage_location_list_state.dart';
import '../bloc/storage_location_save/storage_location_save_bloc.dart';
import '../bloc/storage_location_save/storage_location_save_event.dart';
import '../bloc/storage_location_save/storage_location_save_state.dart';
import '../widgets/storage_location_form_dialog.dart';

class StorageLocationsPage extends StatefulWidget {
  const StorageLocationsPage({super.key});

  @override
  State<StorageLocationsPage> createState() => _StorageLocationsPageState();
}

class _StorageLocationsPageState extends State<StorageLocationsPage> {
  final _searchController = TextEditingController();
  bool _isManager = false;

  @override
  void initState() {
    super.initState();
    _loadAccess();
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
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => GetIt.I<StorageLocationListBloc>()
            ..add(const StorageLocationListStarted()),
        ),
        BlocProvider(create: (_) => GetIt.I<StorageLocationSaveBloc>()),
      ],
      child: BlocListener<StorageLocationSaveBloc, StorageLocationSaveState>(
        listenWhen: (previous, current) =>
            current is StorageLocationSaveSuccess ||
            current is StorageLocationDeleteSuccess ||
            current is StorageLocationSaveFailure,
        listener: (context, state) {
          if (state is StorageLocationSaveSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('บันทึกตำแหน่งสำเร็จ')),
            );
          } else if (state is StorageLocationDeleteSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('ลบตำแหน่งสำเร็จ')),
            );
          } else if (state is StorageLocationSaveFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: _StorageLocationsView(
          searchController: _searchController,
          isManager: _isManager,
          onPrintAll: () => _printLabels(context, printAll: true),
          onPrintLocation: (location) =>
              _printLabels(context, location: location),
        ),
      ),
    );
  }

  Future<void> _printLabels(
    BuildContext context, {
    StorageLocationEntity? location,
    bool printAll = false,
  }) async {
    final listState = context.read<StorageLocationListBloc>().state;
    if (listState is! StorageLocationListReady) {
      return;
    }

    final locations = printAll
        ? listState.filteredLocations
        : location == null
            ? <StorageLocationEntity>[]
            : [location];

    if (locations.isEmpty) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ไม่มีตำแหน่งให้พิมพ์')),
      );
      return;
    }

    try {
      await GetIt.I<GenerateLocationLabelsPdfUseCase>()(locations);
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }
}

class _StorageLocationsView extends StatelessWidget {
  const _StorageLocationsView({
    required this.searchController,
    required this.isManager,
    required this.onPrintAll,
    required this.onPrintLocation,
  });

  final TextEditingController searchController;
  final bool isManager;
  final VoidCallback onPrintAll;
  final ValueChanged<StorageLocationEntity> onPrintLocation;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('ตำแหน่งจัดเก็บ'),
        backgroundColor: AppColors.background,
        actions: [
          TextButton.icon(
            onPressed: onPrintAll,
            icon: const Icon(Icons.print_outlined),
            label: const Text('พิมพ์ทั้งหมด'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CommonTextField(
                      controller: searchController,
                      label: 'ค้นหา',
                      hintText: 'รหัส / ชื่อ / โซน',
                      onChanged: (value) => context
                          .read<StorageLocationListBloc>()
                          .add(StorageLocationListSearchChanged(value)),
                    ),
                  ),
                  if (isManager) ...[
                    SizedBox(width: AppSpacing.md.w),
                    CommonButton(
                      label: 'เพิ่มตำแหน่ง',
                      expand: false,
                      onPressed: () => showStorageLocationFormDialog(
                        context: context,
                        saveBloc: context.read<StorageLocationSaveBloc>(),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: AppSpacing.lg.h),
              Expanded(
                child: BlocBuilder<StorageLocationListBloc,
                    StorageLocationListState>(
                  builder: (context, state) => switch (state) {
                    StorageLocationListInitial() => const Center(
                        child: CircularProgressIndicator(),
                      ),
                    StorageLocationListFailure(:final message) => Center(
                        child: Text(message),
                      ),
                    StorageLocationListReady(:final filteredLocations) =>
                      filteredLocations.isEmpty
                          ? const Center(child: Text('ไม่มีตำแหน่งจัดเก็บ'))
                          : ListView.separated(
                              itemCount: filteredLocations.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: AppSpacing.sm.h),
                              itemBuilder: (context, index) {
                                final location = filteredLocations[index];
                                return _StorageLocationCard(
                                  location: location,
                                  isManager: isManager,
                                  onEdit: () => showStorageLocationFormDialog(
                                    context: context,
                                    saveBloc: context
                                        .read<StorageLocationSaveBloc>(),
                                    location: location,
                                  ),
                                  onDelete: () => _confirmDelete(
                                    context,
                                    location: location,
                                  ),
                                  onPrintLabel: () => onPrintLocation(location),
                                  onManageProducts: () => context.push(
                                    InventoryRoutes.locationProducts(
                                      location.id,
                                    ),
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

  Future<void> _confirmDelete(
    BuildContext context, {
    required StorageLocationEntity location,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ลบตำแหน่ง'),
        content: Text('ลบ "${location.displayLabel}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    context.read<StorageLocationSaveBloc>().add(
          StorageLocationDeleteSubmitted(location),
        );
  }
}

class _StorageLocationCard extends StatelessWidget {
  const _StorageLocationCard({
    required this.location,
    required this.isManager,
    required this.onEdit,
    required this.onDelete,
    required this.onPrintLabel,
    required this.onManageProducts,
  });

  final StorageLocationEntity location;
  final bool isManager;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onPrintLabel;
  final VoidCallback onManageProducts;

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(location.displayLabel, style: AppTypography.headingH3),
                Text(
                  'ลำดับ ${location.sortOrder}'
                  '${location.isActive ? '' : ' · ปิดใช้งาน'}'
                  '${location.stockRowCount > 0 ? ' · มีสต็อก ${location.stockRowCount} รายการ' : ''}',
                  style: AppTypography.bodyS.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onManageProducts,
            icon: const Icon(Icons.inventory_2_outlined),
            tooltip: 'สินค้า',
          ),
          IconButton(
            onPressed: onPrintLabel,
            icon: const Icon(Icons.qr_code_2_outlined),
            tooltip: 'พิมพ์ป้าย',
          ),
          if (isManager) ...[
            IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
    );
  }
}
