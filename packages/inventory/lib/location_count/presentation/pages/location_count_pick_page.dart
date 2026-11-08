import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/inventory_routes.dart';
import '../../../domain/entities/storage_location_entity.dart';
import '../../../presentation/bloc/storage_location_list/storage_location_list_bloc.dart';
import '../../../presentation/bloc/storage_location_list/storage_location_list_event.dart';
import '../../../presentation/bloc/storage_location_list/storage_location_list_state.dart';
import '../../../presentation/widgets/inventory_scan_field.dart';
import '../../domain/usecases/location_count_usecases.dart';

class LocationCountPickPage extends StatefulWidget {
  const LocationCountPickPage({super.key});

  @override
  State<LocationCountPickPage> createState() => _LocationCountPickPageState();
}

class _LocationCountPickPageState extends State<LocationCountPickPage> {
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

  void _handleScan(String value, ParseLocationScanUseCase parseScan) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final locationId = parseScan(trimmed);
    _scanController.clear();
    _scanFocusNode.requestFocus();

    if (locationId != null) {
      context.push(InventoryRoutes.locationCountSession(locationId));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('สแกน QR ตำแหน่ง (POSLOC:...) หรือเลือกจากรายการ')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GetIt.I<StorageLocationListBloc>()
        ..add(const StorageLocationListStarted()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('นับสต็อกตามตำแหน่ง'),
          backgroundColor: AppColors.background,
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xl.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'สแกน QR ตำแหน่ง หรือเลือกจากรายการ',
                  style: AppTypography.bodyM.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: AppSpacing.md.h),
                InventoryScanField(
                  controller: _scanController,
                  focusNode: _scanFocusNode,
                  label: 'สแกน',
                  hintText: 'POSLOC:... หรือบาร์โค้ดตำแหน่ง',
                  onSubmitted: (String value) => _handleScan(
                    value,
                    GetIt.I<ParseLocationScanUseCase>(),
                  ),
                ),
                SizedBox(height: AppSpacing.lg.h),
                Text('ตำแหน่งทั้งหมด', style: AppTypography.headingH3),
                SizedBox(height: AppSpacing.md.h),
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
                                separatorBuilder: (_, _) =>
                                    SizedBox(height: AppSpacing.sm.h),
                                itemBuilder: (context, index) {
                                  final location = filteredLocations[index];
                                  return _LocationPickTile(
                                    location: location,
                                    onTap: () => context.push(
                                      InventoryRoutes.locationCountSession(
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
      ),
    );
  }
}

class _LocationPickTile extends StatelessWidget {
  const _LocationPickTile({
    required this.location,
    required this.onTap,
  });

  final StorageLocationEntity location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md.w),
          child: Row(
            children: [
              const Icon(Icons.place_outlined),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(location.displayLabel, style: AppTypography.headingH3),
                    if (location.stockRowCount > 0)
                      Text(
                        'มีสต็อก ${location.stockRowCount} รายการ',
                        style: AppTypography.bodyS.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
