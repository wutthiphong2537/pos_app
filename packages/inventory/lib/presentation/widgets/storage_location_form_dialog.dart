import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/storage_location_entity.dart';
import '../bloc/storage_location_save/storage_location_save_bloc.dart';
import '../bloc/storage_location_save/storage_location_save_event.dart';
import '../bloc/storage_location_save/storage_location_save_state.dart';

Future<void> showStorageLocationFormDialog({
  required BuildContext context,
  required StorageLocationSaveBloc saveBloc,
  StorageLocationEntity? location,
}) {
  final isEditing = location != null;
  final codeController = TextEditingController(text: location?.code ?? '');
  final nameController = TextEditingController(text: location?.name ?? '');
  final zoneController = TextEditingController(text: location?.zone ?? '');
  final sortOrderController = TextEditingController(
    text: '${location?.sortOrder ?? 0}',
  );
  var isActive = location?.isActive ?? true;

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => BlocProvider.value(
      value: saveBloc,
      child: BlocListener<StorageLocationSaveBloc, StorageLocationSaveState>(
        listenWhen: (previous, current) =>
            current is StorageLocationSaveSuccess ||
            current is StorageLocationSaveFailure,
        listener: (context, state) {
          if (state is StorageLocationSaveSuccess) {
            Navigator.of(dialogContext).pop();
          } else if (state is StorageLocationSaveFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text(
              isEditing ? 'แก้ไขตำแหน่ง' : 'เพิ่มตำแหน่ง',
              style: AppTypography.headingH4,
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CommonTextField(
                    controller: codeController,
                    label: 'รหัสตำแหน่ง',
                    hintText: 'เช่น A-01-1',
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  CommonTextField(
                    controller: nameController,
                    label: 'ชื่อตำแหน่ง',
                    hintText: 'เช่น ชั้น A แถว 1',
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  CommonTextField(
                    controller: zoneController,
                    label: 'โซน (ไม่บังคับ)',
                    hintText: 'เช่น แห้ง / เย็น',
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  CommonTextField(
                    controller: sortOrderController,
                    label: 'ลำดับการจัดเรียง',
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('เปิดใช้งาน'),
                    value: isActive,
                    onChanged: (value) => setDialogState(() => isActive = value),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('ยกเลิก'),
              ),
              BlocBuilder<StorageLocationSaveBloc, StorageLocationSaveState>(
                builder: (context, state) {
                  final isLoading = state is StorageLocationSaveLoading;
                  return TextButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            final code = codeController.text.trim();
                            final name = nameController.text.trim();
                            if (code.isEmpty || name.isEmpty) {
                              return;
                            }

                            final now = DateTime.now();
                            saveBloc.add(
                              StorageLocationSaveSubmitted(
                                StorageLocationEntity(
                                  id: location?.id ?? const Uuid().v4(),
                                  code: code,
                                  name: name,
                                  zone: zoneController.text.trim().isEmpty
                                      ? null
                                      : zoneController.text.trim(),
                                  sortOrder: int.tryParse(
                                        sortOrderController.text.trim(),
                                      ) ??
                                      0,
                                  isActive: isActive,
                                  stockRowCount: location?.stockRowCount ?? 0,
                                  createdAt: location?.createdAt ?? now,
                                  updatedAt: now,
                                ),
                              ),
                            );
                          },
                    child: Text(isEditing ? 'บันทึก' : 'เพิ่ม'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
