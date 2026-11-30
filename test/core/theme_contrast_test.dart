import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niva/core/theme/app_colors.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  const onPrimaryLight = Colors.white;
  const onPrimaryDark = Color(0xFF1B1226); // keep in sync with AppTheme

  void check(String mode, AppColors c, Color onPrimary) {
    group('$mode palette meets WCAG', () {
      test('body text (AA 4.5:1)', () {
        for (final bg in [c.canvas, c.surface, c.surfaceRaised, c.surfaceTint]) {
          expect(contrast(c.textPrimary, bg), greaterThanOrEqualTo(4.5), reason: 'ink on $bg');
        }
      });
      test('secondary text (AA 4.5:1)', () {
        for (final bg in [c.canvas, c.surface, c.surfaceRaised, c.surfaceTint]) {
          expect(contrast(c.textSecondary, bg), greaterThanOrEqualTo(4.5), reason: 'soft ink on $bg');
        }
      });
      test('brand colour readable as text and as button fill', () {
        expect(contrast(c.primary, c.canvas), greaterThanOrEqualTo(4.5));
        expect(contrast(c.primary, c.primarySoft), greaterThanOrEqualTo(4.5));
        expect(contrast(onPrimary, c.primary), greaterThanOrEqualTo(4.5));
      });
      test('state colours visible as icons/graphics (3:1)', () {
        for (final s in [c.success, c.warning, c.danger]) {
          expect(contrast(s, c.surface), greaterThanOrEqualTo(3.0), reason: 'state $s');
        }
      });
      test('category colours visible on cards (>= 2:1, always paired with a label)', () {
        for (final cat in [c.hair, c.skin, c.body, c.movement, c.windDown, c.learning, c.cycle, c.custom]) {
          expect(contrast(cat, c.surface), greaterThanOrEqualTo(2.0), reason: 'category $cat');
        }
      });
    });
  }

  check('Light', AppColors.light, onPrimaryLight);
  check('Dark', AppColors.dark, onPrimaryDark);

  test('lerp and copyWith keep every token', () {
    final mid = AppColors.light.lerp(AppColors.dark, 0.5);
    expect(mid.primary, Color.lerp(AppColors.light.primary, AppColors.dark.primary, 0.5));
    expect(AppColors.light.copyWith(primary: Colors.red).primary, Colors.red);
    expect(AppColors.light.copyWith(primary: Colors.red).accent, AppColors.light.accent);
  });
}
