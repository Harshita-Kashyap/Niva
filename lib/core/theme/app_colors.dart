import 'package:flutter/material.dart';

/// "Moonstone & Amethyst" design tokens.
///
/// Never hard-code a colour in a widget. Pull it from here via
/// `AppColors.of(context)` so light/dark and any future theme stay in one place.
/// Text/background pairs are verified to meet WCAG AA (4.5:1) in
/// `test/core/theme_contrast_test.dart`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceTint,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.primary,
    required this.primarySoft,
    required this.accent,
    required this.success,
    required this.warning,
    required this.danger,
    required this.hair,
    required this.skin,
    required this.body,
    required this.movement,
    required this.windDown,
    required this.learning,
    required this.cycle,
    required this.custom,
  });

  final Color canvas; // page background (Pearl)
  final Color surface; // cards
  final Color surfaceRaised; // sheets, nav
  final Color surfaceTint; // chips, inputs, subtle panels
  final Color textPrimary; // ink
  final Color textSecondary; // soft ink
  final Color divider; // hairlines
  final Color primary; // brand: buttons, active nav, focus
  final Color primarySoft; // selected backgrounds
  final Color accent; // champagne: sparkles, highlights (decorative)
  final Color success;
  final Color warning;
  final Color danger;
  final Color hair; // Hair — orchid
  final Color skin; // Skin — rosewood
  final Color body; // Body — lagoon
  final Color movement; // Movement — amber
  final Color windDown; // Mind — indigo
  final Color learning; // Learning — jade
  final Color cycle; // Cycle — berry
  final Color custom; // Custom — taupe

  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>()!;

  /// Signature gradient (hero orb, primary moments). One per screen, max.
  LinearGradient get signature => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, hair, skin],
      );

  /// Brand-tinted vertical wash used behind hero areas.
  LinearGradient get glow => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [primary.withValues(alpha: 0.10), canvas.withValues(alpha: 0)],
      );

  static const light = AppColors(
    canvas: Color(0xFFF8F5F2),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceTint: Color(0xFFF1ECF3),
    textPrimary: Color(0xFF1F1B24),
    textSecondary: Color(0xFF6B6474),
    divider: Color(0xFFE6DFE8),
    primary: Color(0xFF5B3E7A),
    primarySoft: Color(0xFFE9E0F2),
    accent: Color(0xFFC9A66B),
    success: Color(0xFF3F8F6B),
    warning: Color(0xFFB87A2E),
    danger: Color(0xFFB8454F),
    hair: Color(0xFF8B6BB1),
    skin: Color(0xFFD98F8A),
    body: Color(0xFF5FA3A0),
    movement: Color(0xFFE0A458),
    windDown: Color(0xFF5C6FB5),
    learning: Color(0xFF4F9D7F),
    cycle: Color(0xFFC65D7B),
    custom: Color(0xFFA58D7A),
  );

  static const dark = AppColors(
    canvas: Color(0xFF14111A),
    surface: Color(0xFF1D1925),
    surfaceRaised: Color(0xFF241F2E),
    surfaceTint: Color(0xFF272131),
    textPrimary: Color(0xFFF1EDF5),
    textSecondary: Color(0xFFA59DB0),
    divider: Color(0xFF342D40),
    primary: Color(0xFFB79AE0),
    primarySoft: Color(0xFF3A2A52),
    accent: Color(0xFFE3C48A),
    success: Color(0xFF6CC49A),
    warning: Color(0xFFE0A458),
    danger: Color(0xFFE27C86),
    hair: Color(0xFFA98BD0),
    skin: Color(0xFFE6A6A1),
    body: Color(0xFF7CC0BC),
    movement: Color(0xFFEBB872),
    windDown: Color(0xFF8A9BE0),
    learning: Color(0xFF72BE9F),
    cycle: Color(0xFFDE7F9B),
    custom: Color(0xFFC0A995),
  );

  @override
  AppColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceTint,
    Color? textPrimary,
    Color? textSecondary,
    Color? divider,
    Color? primary,
    Color? primarySoft,
    Color? accent,
    Color? success,
    Color? warning,
    Color? danger,
    Color? hair,
    Color? skin,
    Color? body,
    Color? movement,
    Color? windDown,
    Color? learning,
    Color? cycle,
    Color? custom,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceTint: surfaceTint ?? this.surfaceTint,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      divider: divider ?? this.divider,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      accent: accent ?? this.accent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      hair: hair ?? this.hair,
      skin: skin ?? this.skin,
      body: body ?? this.body,
      movement: movement ?? this.movement,
      windDown: windDown ?? this.windDown,
      learning: learning ?? this.learning,
      cycle: cycle ?? this.cycle,
      custom: custom ?? this.custom,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceTint: Color.lerp(surfaceTint, other.surfaceTint, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      hair: Color.lerp(hair, other.hair, t)!,
      skin: Color.lerp(skin, other.skin, t)!,
      body: Color.lerp(body, other.body, t)!,
      movement: Color.lerp(movement, other.movement, t)!,
      windDown: Color.lerp(windDown, other.windDown, t)!,
      learning: Color.lerp(learning, other.learning, t)!,
      cycle: Color.lerp(cycle, other.cycle, t)!,
      custom: Color.lerp(custom, other.custom, t)!,
    );
  }
}
