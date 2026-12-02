import 'package:flutter/material.dart';

/// Soft DreamsPOS card/hover shadows (Figma: shadow / Hover).
abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x78E7E7E7),
      offset: Offset(0, 4),
      blurRadius: 24,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> cardHover = [
    BoxShadow(
      color: Color(0x45BEBEBE),
      offset: Offset(0, 4),
      blurRadius: 40,
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> brandSoft = [
    BoxShadow(
      color: Color(0x4DFE9F43),
      offset: Offset(0, 4),
      blurRadius: 10,
      spreadRadius: 0,
    ),
  ];
}
