import 'package:flutter/material.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';

/// Reusable button component with multiple variants
/// Variantes disponibles para el botÃƒÂ³n.
enum AppButtonVariant {
  /// BotÃƒÂ³n principal con color sÃƒÂ³lido primario.
  primary,

  /// BotÃƒÂ³n secundario con color de acento.
  secondary,

  /// BotÃƒÂ³n con borde y fondo transparente.
  outline,

  /// BotÃƒÂ³n de texto plano sin bordes ni fondo.
  text,

  /// BotÃƒÂ³n para acciones destructivas o de error.
  danger,
}

/// TamaÃƒÂ±os predefinidos para el botÃƒÂ³n.
enum AppButtonSize {
  /// TamaÃƒÂ±o pequeÃƒÂ±o (40px de altura).
  small,

  /// TamaÃƒÂ±o estÃƒÂ¡ndar (48px de altura).
  medium,

  /// TamaÃƒÂ±o grande (56px de altura).
  large,
}

/// BotÃƒÂ³n personalizado que sigue el sistema de diseÃƒÂ±o de la aplicaciÃƒÂ³n.
class AppButton extends StatelessWidget {
  /// Crea un [AppButton] con parÃƒÂ¡metros configurables.
  const AppButton({
    required this.label,
    super.key,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
  });

  /// Texto que se muestra en el botÃƒÂ³n.
  final String label;

  /// AcciÃƒÂ³n a ejecutar al presionar el botÃƒÂ³n.
  final VoidCallback? onPressed;

  /// Estilo visual del botÃƒÂ³n.
  final AppButtonVariant variant;

  /// TamaÃƒÂ±o fÃƒÂ­sico del botÃƒÂ³n.
  final AppButtonSize size;

  /// Icono opcional que se muestra antes del texto.
  final IconData? icon;

  /// Indica si el botÃƒÂ³n estÃƒÂ¡ en estado de carga (muestra un spinner).
  final bool isLoading;

  /// Indica si el botÃƒÂ³n debe ocupar todo el ancho disponible.
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: _getHeight(),
      child: _buildButton(context),
    );
  }

  double _getHeight() {
    return switch (size) {
      AppButtonSize.small => 40,
      AppButtonSize.medium => 48,
      AppButtonSize.large => 56,
    };
  }

  EdgeInsets _getPadding() {
    return switch (size) {
      AppButtonSize.small => const EdgeInsets.symmetric(horizontal: 16),
      AppButtonSize.medium => const EdgeInsets.symmetric(horizontal: 24),
      AppButtonSize.large => const EdgeInsets.symmetric(horizontal: 32),
    };
  }

  TextStyle _getTextStyle() {
    return switch (size) {
      AppButtonSize.small => AppTypography.buttonSmall,
      AppButtonSize.medium => AppTypography.buttonMedium,
      AppButtonSize.large => AppTypography.buttonLarge,
    };
  }

  Widget _buildButton(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getLoadingColor(context),
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: _getIconSize()),
                const SizedBox(width: 8),
              ],
              AppText(label),
            ],
          );

    return switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: _getPadding(),
          textStyle: _getTextStyle(),
        ),
        child: child,
      ),
      AppButtonVariant.secondary => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.secondary,
          foregroundColor: colorScheme.onSecondary,
          padding: _getPadding(),
          textStyle: _getTextStyle(),
        ),
        child: child,
      ),
      AppButtonVariant.outline => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          padding: _getPadding(),
          textStyle: _getTextStyle(),
          side: BorderSide(color: colorScheme.primary),
          foregroundColor: colorScheme.primary,
        ),
        child: child,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: isLoading ? null : onPressed,
        style: TextButton.styleFrom(
          padding: _getPadding(),
          textStyle: _getTextStyle(),
        ),
        child: child,
      ),
      AppButtonVariant.danger => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.error,
          foregroundColor: colorScheme.onError,
          padding: _getPadding(),
          textStyle: _getTextStyle(),
        ),
        child: child,
      ),
    };
  }

  double _getIconSize() {
    return switch (size) {
      AppButtonSize.small => 16,
      AppButtonSize.medium => 20,
      AppButtonSize.large => 24,
    };
  }

  Color _getLoadingColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return switch (variant) {
      AppButtonVariant.primary => colorScheme.onPrimary,
      AppButtonVariant.secondary => colorScheme.onSecondary,
      AppButtonVariant.outline => colorScheme.primary,
      AppButtonVariant.text => colorScheme.primary,
      AppButtonVariant.danger => colorScheme.onError,
    };
  }
}
