import 'dart:io';

import 'package:app_design_system/app_design_system.dart';
import 'package:flutter/material.dart';

class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({
    super.key,
    this.imageLocalPath,
    this.imageUrl,
    this.placeholderLabel,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.backgroundColor,
    this.placeholder,
  });

  final String? imageLocalPath;
  final String? imageUrl;
  final String? placeholderLabel;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;

  /// Shown instead of the default placeholder when there is no image.
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.sm.r);
    final path = imageLocalPath;

    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.file(
          File(path),
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, _, _) => _buildRemoteOrPlaceholder(radius),
        ),
      );
    }

    return _buildRemoteOrPlaceholder(radius);
  }

  Widget _buildRemoteOrPlaceholder(BorderRadius radius) {
    final url = imageUrl?.trim();
    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.network(
          url,
          fit: fit,
          width: double.infinity,
          height: double.infinity,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return child;
            }
            if (placeholder != null) {
              return placeholder!;
            }
            return _Placeholder(
              label: placeholderLabel,
              borderRadius: radius,
              backgroundColor: backgroundColor,
              showSpinner: true,
            );
          },
          errorBuilder: (_, _, _) =>
              placeholder ??
              _Placeholder(
                label: placeholderLabel,
                borderRadius: radius,
                backgroundColor: backgroundColor,
              ),
        ),
      );
    }

    return placeholder ??
        _Placeholder(
          label: placeholderLabel,
          borderRadius: radius,
          backgroundColor: backgroundColor,
        );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    this.label,
    required this.borderRadius,
    this.backgroundColor,
    this.showSpinner = false,
  });

  final String? label;
  final BorderRadius borderRadius;
  final Color? backgroundColor;
  final bool showSpinner;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFF4A4A4A),
        borderRadius: borderRadius,
      ),
      child: Center(
        child: showSpinner
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2.w,
                  color: AppColors.onPrimary,
                ),
              )
            : label == null || label!.isEmpty
            ? Icon(
                Icons.image_outlined,
                size: 24.sp,
                color: AppColors.onPrimary,
              )
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm.w),
                child: Text(
                  label!,
                  style: AppTypography.bodyM.copyWith(
                    color: AppColors.onPrimary,
                    fontSize: 11.sp,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
      ),
    );
  }
}
