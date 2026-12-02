import 'package:flutter/material.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';

/// Empty state placeholder
class AppEmptyState extends StatelessWidget {
  /// Crea un [AppEmptyState] para mostrar cuando no hay datos.
  const AppEmptyState({
    required this.icon,
    required this.title,
    super.key,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// Icono descriptivo del estado vacÃƒÂ­o.
  final IconData icon;

  /// TÃƒÂ­tulo principal del mensaje de estado vacÃƒÂ­o.
  final String title;

  /// Mensaje secundario detallado (opcional).
  final String? message;

  /// Etiqueta para un botÃƒÂ³n de acciÃƒÂ³n (opcional).
  final String? actionLabel;

  /// FunciÃƒÂ³n a ejecutar cuando se presiona el botÃƒÂ³n de acciÃƒÂ³n.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            AppText(
              title,
              style: AppTypography.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              AppText(
                message!,
                style: AppTypography.bodyMedium.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: AppText(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Loading state placeholder
class AppLoading extends StatelessWidget {
  /// Crea un [AppLoading] para mostrar durante procesos de carga.
  const AppLoading({super.key, this.message});

  /// Mensaje opcional que se muestra debajo del indicador de carga.
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          if (message != null) ...[
            const SizedBox(height: 16),
            AppText(
              message!,
              style: AppTypography.bodyMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Error state placeholder
class AppError extends StatelessWidget {
  /// Crea un [AppError] para mostrar advertencias o fallos.
  const AppError({super.key, this.title, this.message, this.onRetry});

  /// TÃƒÂ­tulo del error.
  final String? title;

  /// Mensaje detallado del error (opcional).
  final String? message;

  /// FunciÃƒÂ³n opcional para reintentar la operaciÃƒÂ³n fallida.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.danger,
              ),
            ),
            const SizedBox(height: 24),
            AppText(
              title ?? S.of(context).error,
              style: AppTypography.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              AppText(
                message!,
                style: AppTypography.bodyMedium.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: AppText(S.of(context).retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
