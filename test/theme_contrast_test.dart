import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_theme.dart';

double _contrast(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('central light-theme text tokens meet WCAG AA', () {
    const scheme = ColorScheme.light(
      onSurface: AppColors.textPrimary,
      surfaceContainerHighest: AppColors.surfaceVariant,
      onSurfaceVariant: AppColors.textSecondary,
    );
    expect(
      _contrast(scheme.onSurface, scheme.surface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.textSmokedBlack, AppColors.surface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(scheme.onSurfaceVariant, scheme.surface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.textTertiary, AppColors.surface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.onWarning, AppColors.warning),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('central dark-theme text tokens meet WCAG AA', () {
    const scheme = ColorScheme.dark(
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textPrimaryDark,
      surfaceContainerHighest: AppColors.surfaceVariantDark,
      onSurfaceVariant: AppColors.textSecondaryDark,
    );
    expect(
      _contrast(scheme.onSurface, scheme.surface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(scheme.onSurfaceVariant, scheme.surface),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.textTertiaryDark, AppColors.surfaceDark),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.textPrimaryDark, AppColors.surfaceVariantDark),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(AppColors.textOnPrimary, AppColors.successDark),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('dark theme wires dark-specific foreground tokens', () {
    final theme = AppTheme.darkTheme;
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.onSurface, AppColors.textPrimaryDark);
    expect(theme.colorScheme.onSurfaceVariant, AppColors.textSecondaryDark);
    expect(
      theme.inputDecorationTheme.hintStyle?.color,
      AppColors.textTertiaryDark,
    );
    expect(theme.listTileTheme.iconColor, AppColors.textSecondaryDark);
  });
}
