import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../bloc/product_form/form/product_form_bloc.dart';
import '../bloc/product_form/form/product_form_event.dart';
import '../bloc/product_form/form/product_form_state.dart';
import 'product_thumbnail.dart';

class ProductImagePicker extends StatelessWidget {
  const ProductImagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductFormBloc, ProductFormState>(
      builder: (context, state) {
        if (state is! ProductFormReady) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'รูปภาพสินค้า',
              style: AppTypography.captionM.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: AppSpacing.sm.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96.w,
                  height: 96.w,
                  child: ProductThumbnail(
                    imageLocalPath: state.displayImagePath,
                    imageUrl: state.displayImageUrl,
                    placeholderLabel: state.name.trim().isEmpty
                        ? null
                        : state.name.trim(),
                  ),
                ),
                SizedBox(width: AppSpacing.md.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CommonButton(
                        label: 'ถ่ายรูป',
                        variant: CommonButtonVariant.secondary,
                        onPressed: () => _pickImage(context, ImageSource.camera),
                      ),
                      SizedBox(height: AppSpacing.sm.h),
                      CommonButton(
                        label: 'เลือกรูป',
                        variant: CommonButtonVariant.secondary,
                        onPressed: () => _pickImage(context, ImageSource.gallery),
                      ),
                      if (state.hasDisplayImage) ...[
                        SizedBox(height: AppSpacing.sm.h),
                        CommonButton(
                          label: 'ลบรูป',
                          variant: CommonButtonVariant.secondary,
                          onPressed: () => context
                              .read<ProductFormBloc>()
                              .add(const ProductFormImageRemoved()),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 80,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (!context.mounted || file == null) {
      return;
    }

    context.read<ProductFormBloc>().add(ProductFormImagePicked(file.path));
  }
}
