import 'package:flutter/material.dart';

/// Keep in sync with `laundryColor.model.ts` in pos_web.
class StampCardPalette {
  const StampCardPalette({
    required this.bgFrom,
    required this.bgMid,
    required this.bgTo,
    required this.accent,
    required this.accentLight,
    required this.accentDark,
    required this.ink,
    required this.muted,
    required this.slotBg,
    required this.slotBorder,
    required this.slotText,
    required this.rewardBg,
    required this.rewardTile,
    required this.rewardBorder,
    required this.rewardInk,
  });

  final Color bgFrom;
  final Color bgMid;
  final Color bgTo;
  final Color accent;
  final Color accentLight;
  final Color accentDark;
  final Color ink;
  final Color muted;
  final Color slotBg;
  final Color slotBorder;
  final Color slotText;
  final Color rewardBg;
  final Color rewardTile;
  final Color rewardBorder;
  final Color rewardInk;

  static StampCardPalette of(String color) =>
      _palettes[color] ?? _palettes['purple']!;
}

const _palettes = <String, StampCardPalette>{
  'purple': StampCardPalette(
    bgFrom: Color(0xFFE4DBFF),
    bgMid: Color(0xFFEDE7FF),
    bgTo: Color(0xFFE3EEFF),
    accent: Color(0xFF6D4AFF),
    accentLight: Color(0xFF8F74FF),
    accentDark: Color(0xFF5A36E8),
    ink: Color(0xFF2A2150),
    muted: Color(0xFF5B5280),
    slotBg: Color(0xFFF4F1FF),
    slotBorder: Color(0xFFC9BCF7),
    slotText: Color(0xFF6F62A3),
    rewardBg: Color(0xFFFFF1E2),
    rewardTile: Color(0xFFFFDDBB),
    rewardBorder: Color(0xFFF5A65B),
    rewardInk: Color(0xFFB45309),
  ),
  'blue': StampCardPalette(
    bgFrom: Color(0xFFD6E8FF),
    bgMid: Color(0xFFE6F1FF),
    bgTo: Color(0xFFE0F7FA),
    accent: Color(0xFF2F6FED),
    accentLight: Color(0xFF5B93FF),
    accentDark: Color(0xFF1F56C9),
    ink: Color(0xFF172B4D),
    muted: Color(0xFF4A5F80),
    slotBg: Color(0xFFF0F6FF),
    slotBorder: Color(0xFFB5CFF5),
    slotText: Color(0xFF56709A),
    rewardBg: Color(0xFFFFF1E2),
    rewardTile: Color(0xFFFFDDBB),
    rewardBorder: Color(0xFFF5A65B),
    rewardInk: Color(0xFFB45309),
  ),
  'teal': StampCardPalette(
    bgFrom: Color(0xFFCFF1EC),
    bgMid: Color(0xFFE2F7F3),
    bgTo: Color(0xFFE3F1FF),
    accent: Color(0xFF0E8F82),
    accentLight: Color(0xFF2BB3A3),
    accentDark: Color(0xFF0B6F65),
    ink: Color(0xFF123B37),
    muted: Color(0xFF43665F),
    slotBg: Color(0xFFEEF9F7),
    slotBorder: Color(0xFFA9DCD4),
    slotText: Color(0xFF4C7D75),
    rewardBg: Color(0xFFFFF1E2),
    rewardTile: Color(0xFFFFDDBB),
    rewardBorder: Color(0xFFF5A65B),
    rewardInk: Color(0xFFB45309),
  ),
  'green': StampCardPalette(
    bgFrom: Color(0xFFD5F2DC),
    bgMid: Color(0xFFE6F7E9),
    bgTo: Color(0xFFF3F8DC),
    accent: Color(0xFF23924F),
    accentLight: Color(0xFF45B26E),
    accentDark: Color(0xFF1A7340),
    ink: Color(0xFF173B25),
    muted: Color(0xFF486B55),
    slotBg: Color(0xFFF0F9F2),
    slotBorder: Color(0xFFB3DEBF),
    slotText: Color(0xFF537D60),
    rewardBg: Color(0xFFFFF1E2),
    rewardTile: Color(0xFFFFDDBB),
    rewardBorder: Color(0xFFF5A65B),
    rewardInk: Color(0xFFB45309),
  ),
  'orange': StampCardPalette(
    bgFrom: Color(0xFFFFE2C6),
    bgMid: Color(0xFFFFEEE0),
    bgTo: Color(0xFFFFF6D9),
    accent: Color(0xFFE06A12),
    accentLight: Color(0xFFF5923F),
    accentDark: Color(0xFFB04F08),
    ink: Color(0xFF4A2A10),
    muted: Color(0xFF7D5A3E),
    slotBg: Color(0xFFFFF5EC),
    slotBorder: Color(0xFFF3C9A3),
    slotText: Color(0xFF96684A),
    rewardBg: Color(0xFFF1ECFF),
    rewardTile: Color(0xFFE4DBFF),
    rewardBorder: Color(0xFFA994F5),
    rewardInk: Color(0xFF5A36E8),
  ),
  'pink': StampCardPalette(
    bgFrom: Color(0xFFFFD9E8),
    bgMid: Color(0xFFFFE8F1),
    bgTo: Color(0xFFF1E6FF),
    accent: Color(0xFFD93A7C),
    accentLight: Color(0xFFF06AA0),
    accentDark: Color(0xFFB4235F),
    ink: Color(0xFF4D1A30),
    muted: Color(0xFF7F5266),
    slotBg: Color(0xFFFFF1F6),
    slotBorder: Color(0xFFF3BCD2),
    slotText: Color(0xFF9C5F78),
    rewardBg: Color(0xFFFFF1E2),
    rewardTile: Color(0xFFFFDDBB),
    rewardBorder: Color(0xFFF5A65B),
    rewardInk: Color(0xFFB45309),
  ),
};
