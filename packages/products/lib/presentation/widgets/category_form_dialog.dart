import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/category_entity.dart';
import '../bloc/category_save/category_save_bloc.dart';
import '../bloc/category_save/category_save_event.dart';
import '../bloc/category_save/category_save_state.dart';

Future<void> showCategoryFormDialog({
  required BuildContext context,
  required CategorySaveBloc saveBloc,
  CategoryEntity? category,
}) {
  final isEditing = category != null;
  final controller = TextEditingController(text: category?.name ?? '');

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => BlocProvider.value(
      value: saveBloc,
      child: BlocListener<CategorySaveBloc, CategorySaveState>(
        listenWhen: _categoryDialogListenWhen,
        listener: (context, state) => _onCategoryDialogState(
          dialogContext,
          state,
        ),
        child: AlertDialog(
          backgroundColor: AppColors.surface,
          title: Text(
            isEditing ? 'แก้ไขหมวดหมู่' : 'เพิ่มหมวดหมู่',
            style: AppTypography.headingH4,
          ),
          content: CommonTextField(
            controller: controller,
            label: 'ชื่อหมวดหมู่',
            hintText: 'เช่น เครื่องดื่ม',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('ยกเลิก'),
            ),
            BlocBuilder<CategorySaveBloc, CategorySaveState>(
              builder: (context, state) {
                final isLoading = state is CategorySaveLoading;
                return TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          final name = controller.text.trim();
                          if (name.isEmpty) {
                            return;
                          }

                          final now = DateTime.now();
                          saveBloc.add(
                            CategorySaveSubmitted(
                              CategoryEntity(
                                id: category?.id ?? const Uuid().v4(),
                                name: name,
                                sortOrder: category?.sortOrder ?? 0,
                                createdAt: category?.createdAt ?? now,
                                updatedAt: now,
                                productCount: category?.productCount ?? 0,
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
  );
}

bool _categoryDialogListenWhen(
  CategorySaveState previous,
  CategorySaveState current,
) =>
    current is CategorySaveSuccess || current is CategorySaveFailure;

void _onCategoryDialogState(
  BuildContext dialogContext,
  CategorySaveState state,
) {
  switch (state) {
    case CategorySaveSuccess():
      Navigator.of(dialogContext).pop();
    case CategorySaveFailure(:final message):
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        SnackBar(content: Text(message)),
      );
    default:
      break;
  }
}
