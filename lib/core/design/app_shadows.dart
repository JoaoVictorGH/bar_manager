import 'package:flutter/material.dart';

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> cardNormal = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 8,
      spreadRadius: 0,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> cardElevated = [
    BoxShadow(
      color: Color(0x24000000),
      blurRadius: 16,
      spreadRadius: 0,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> cardHover = [
    BoxShadow(
      color: Color(0x40000000),
      blurRadius: 36,
      spreadRadius: 0,
      offset: Offset(0, 8),
    ),
  ];

  static BoxShadow hero({Color color = const Color(0x40FF8A00)}) {
    return BoxShadow(
      color: color,
      blurRadius: 32,
      spreadRadius: 0,
      offset: const Offset(0, 8),
    );
  }

  static const List<BoxShadow> button = [
    BoxShadow(
      color: Color(0x2E000000),
      blurRadius: 12,
      spreadRadius: 0,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x18000000),
      blurRadius: 12,
      spreadRadius: 0,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> glow = [
    BoxShadow(
      color: Color(0x20FF8A00),
      blurRadius: 24,
      spreadRadius: 0,
      offset: Offset.zero,
    ),
  ];

  static BoxShadow moduleGlow(Color color) {
    return BoxShadow(
      color: color.withValues(alpha: 0.15),
      blurRadius: 24,
      spreadRadius: 0,
      offset: Offset.zero,
    );
  }
}
