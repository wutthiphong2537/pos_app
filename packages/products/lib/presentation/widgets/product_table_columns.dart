import 'package:flutter/material.dart';

/// Shared product table column widths (logical px) so header and rows stay aligned.
abstract final class ProductTableColumns {
  static const double horizontalPadding = 16;
  static const double sku = 110;
  static const double nameMin = 220;
  static const double category = 130;
  static const double price = 100;
  static const double unit = 72;
  static const double stock = 80;
  static const double status = 152;
  static const double actions = 88;

  static const double minWidth =
      horizontalPadding * 2 +
      sku +
      nameMin +
      category +
      price +
      unit +
      stock +
      status +
      actions;

  static Widget cell({
    required double width,
    required Widget child,
    Alignment alignment = Alignment.centerLeft,
  }) {
    return SizedBox(
      width: width,
      child: Align(alignment: alignment, child: child),
    );
  }
}
