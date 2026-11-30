import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_radius.dart';

/// Builds Niva's light and dark themes ("Moonstone & Amethyst").
/// Every component theme is set here so screens never need one-off styling.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light, AppColors.light);
  static ThemeData get dark => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors c) {
    final isDark = brightness == Brightness.dark;
    final onPrimary = isDark ? const Color(0xFF1B1226) : Colors.white;

    final scheme = ColorScheme.fromSeed(seedColor: c.primary, brightness: brightness).copyWith(
      primary: c.primary,
      onPrimary: onPrimary,
      primaryContainer: c.primarySoft,
      onPrimaryContainer: c.textPrimary,
      secondary: c.accent,
      surface: c.canvas,
      onSurface: c.textPrimary,
      surfaceContainerHighest: c.surfaceTint,
      outline: c.divider,
      outlineVariant: c.divider,
      error: c.danger,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      fontFamily: GoogleFonts.dmSans().fontFamily,
    );

    // Soft serif for expressive moments (greetings, big numbers); DM Sans for UI.
    final serif = GoogleFonts.frauncesTextTheme(base.textTheme);
    final ui = GoogleFonts.dmSansTextTheme(base.textTheme);
    final text = ui.copyWith(
      displayLarge: serif.displayLarge?.copyWith(fontSize: 44, fontWeight: FontWeight.w500, color: c.textPrimary, height: 1.1),
      displayMedium: serif.displayMedium?.copyWith(fontSize: 32, fontWeight: FontWeight.w500, color: c.textPrimary, height: 1.15),
      headlineMedium: serif.headlineMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w600, color: c.textPrimary),
      titleLarge: ui.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: c.textPrimary, height: 1.3),
      titleMedium: ui.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: c.textPrimary),
      labelLarge: ui.labelLarge?.copyWith(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8, color: c.textSecondary),
      bodyLarge: ui.bodyLarge?.copyWith(fontSize: 16, height: 1.5, color: c.textPrimary),
      bodyMedium: ui.bodyMedium?.copyWith(fontSize: 14, height: 1.45, color: c.textSecondary),
      bodySmall: ui.bodySmall?.copyWith(fontSize: 13, height: 1.4, color: c.textSecondary),
    );

    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button));
    const buttonPadding = EdgeInsets.symmetric(horizontal: 22, vertical: 14);
    const buttonMin = Size(48, 48);

    // Material motion: shared-axis (horizontal) for every pushed screen.
    const sharedAxis = SharedAxisPageTransitionsBuilder(transitionType: SharedAxisTransitionType.horizontal);

    return base.copyWith(
      textTheme: text,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: sharedAxis,
        TargetPlatform.iOS: sharedAxis,
        TargetPlatform.windows: sharedAxis,
        TargetPlatform.macOS: sharedAxis,
        TargetPlatform.linux: sharedAxis,
      }),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: serif.headlineMedium?.copyWith(fontSize: 24, fontWeight: FontWeight.w600, color: c.textPrimary),
        iconTheme: IconThemeData(color: c.textPrimary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: onPrimary,
          minimumSize: buttonMin,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.titleMedium,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: onPrimary,
          elevation: 0,
          minimumSize: buttonMin,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primary,
          minimumSize: buttonMin,
          padding: buttonPadding,
          side: BorderSide(color: c.divider, width: 1.5),
          shape: buttonShape,
          textStyle: text.titleMedium,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: c.primary, minimumSize: const Size(48, 44), textStyle: text.titleMedium),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: c.textPrimary, minimumSize: const Size(48, 48)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary,
        foregroundColor: onPrimary,
        elevation: 0,
        highlightElevation: 0,
        shape: const StadiumBorder(),
        extendedTextStyle: text.titleMedium?.copyWith(color: onPrimary),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceTint,
        selectedColor: c.primarySoft,
        disabledColor: c.surfaceTint,
        side: BorderSide.none,
        showCheckmark: false,
        labelStyle: text.bodyMedium?.copyWith(color: c.textPrimary),
        secondaryLabelStyle: text.bodyMedium?.copyWith(color: c.primary, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.control + 4)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceTint,
        hintStyle: text.bodyMedium?.copyWith(color: c.textSecondary.withValues(alpha: 0.8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.danger, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.danger, width: 1.5)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: c.surfaceTint,
          foregroundColor: c.textSecondary,
          selectedBackgroundColor: c.primarySoft,
          selectedForegroundColor: c.primary,
          side: BorderSide.none,
          textStyle: text.bodyMedium,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : Colors.transparent),
        checkColor: WidgetStatePropertyAll(onPrimary),
        side: BorderSide(color: c.divider, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? onPrimary : c.textSecondary),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primary : c.surfaceTint),
        trackOutlineColor: WidgetStatePropertyAll(c.divider),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.primary,
        textColor: c.textPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? c.surfaceTint : c.textPrimary,
        contentTextStyle: text.bodyMedium?.copyWith(color: isDark ? c.textPrimary : c.canvas),
        actionTextColor: isDark ? c.primary : c.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 96), // clears the floating nav bar
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: text.titleLarge,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: c.surfaceRaised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: c.divider,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: c.primarySoft,
        selectedIconTheme: IconThemeData(color: c.primary),
        unselectedIconTheme: IconThemeData(color: c.textSecondary),
        selectedLabelTextStyle: text.bodySmall?.copyWith(color: c.primary, fontWeight: FontWeight.w600),
        unselectedLabelTextStyle: text.bodySmall,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary, linearTrackColor: c.surfaceTint),
      extensions: [c],
    );
  }
}
