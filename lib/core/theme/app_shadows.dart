import 'package:flutter/material.dart';

/// Two elevation levels only. In dark mode shadows vanish into the
/// background, so depth comes from a hairline border instead.
class AppShadows {
  AppShadows._();

  static bool _dark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;

  /// Resting cards.
  static List<BoxShadow> soft(BuildContext c) => _dark(c)
      ? const []
      : [
          BoxShadow(
            color: const Color(0xFF1F1B24).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ];

  /// Floating things: nav bar, hero card, FAB.
  static List<BoxShadow> lifted(BuildContext c) => _dark(c)
      ? const []
      : [
          BoxShadow(
            color: const Color(0xFF1F1B24).withValues(alpha: 0.10),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ];

  /// Hairline used in dark mode instead of a shadow (transparent in light).
  static Border? hairline(BuildContext c, Color divider) =>
      _dark(c) ? Border.all(color: divider, width: 1) : null;
}