import 'package:flutter/animation.dart';

/// Motion tokens. Nothing in Niva animates outside of these — motion should
/// confirm, guide or delight, never block. UI transitions stay in 120–500 ms.
class AppMotion {
  AppMotion._();

  // Durations
  static const Duration micro = Duration(milliseconds: 160); // check, icon, chip
  static const Duration quick = Duration(milliseconds: 200); // small reveals
  static const Duration standard = Duration(milliseconds: 320); // cards, nav, sheets
  static const Duration emphasis = Duration(milliseconds: 500); // shared-axis, hero moves
  static const Duration ambient = Duration(milliseconds: 1200); // orb, garden, breathing
  static const Duration celebrate = Duration(milliseconds: 1100); // sparkle burst

  // Curves
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;
  static const Curve playful = Curves.easeOutBack;
  static const Curve spring = Curves.elasticOut;
  static const Curve ambientCurve = Curves.easeInOut;
}
