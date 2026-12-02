import 'package:flutter/material.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';

/// Construye el tema centralizado de los interruptores.
SwitchThemeData buildSwitchTheme({required bool isDark}) => SwitchThemeData(
  thumbColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return isDark ? AppColors.primaryDarkTheme : AppColors.primary;
    }
    return isDark ? AppColors.iconInactiveDark : AppColors.textTertiary;
  }),
  trackColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return (isDark ? AppColors.primaryDarkTheme : AppColors.primary)
          .withValues(alpha: 0.5);
    }
    return isDark
        ? AppColors.borderDark
        : AppColors.border.withValues(alpha: 0.5);
  }),
);
