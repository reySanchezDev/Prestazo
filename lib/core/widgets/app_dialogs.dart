/// Reusable localized dialog components.
library;

import 'package:flutter/material.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/widgets/app_text.dart';
import 'package:prestamos_app/l10n/app_localizations.dart';

/// Shows a localized confirmation dialog.
Future<bool?> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmText,
  String? cancelText,
  Color? confirmColor,
  bool isDangerous = false,
}) async {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final s = S.of(ctx);
      return AlertDialog(
        title: AppText(title),
        content: AppText(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: AppText(cancelText ?? s.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDangerous
                  ? AppColors.danger
                  : (confirmColor ?? AppColors.primary),
            ),
            child: AppText(confirmText ?? s.confirm),
          ),
        ],
      );
    },
  );
}

/// Shows a localized error dialog.
Future<void> showErrorDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? buttonText,
}) async {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final s = S.of(ctx);
      return AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.danger),
            const SizedBox(width: 8),
            AppText(title),
          ],
        ),
        content: AppText(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: AppText(buttonText ?? s.ok),
          ),
        ],
      );
    },
  );
}

/// Shows a localized success dialog.
Future<void> showSuccessDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? buttonText,
}) async {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final s = S.of(ctx);
      return AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: AppColors.success),
            const SizedBox(width: 8),
            AppText(title),
          ],
        ),
        content: AppText(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: AppText(buttonText ?? s.ok),
          ),
        ],
      );
    },
  );
}

/// Shows a localized informational dialog.
Future<void> showInfoDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? buttonText,
}) async {
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final s = S.of(ctx);
      return AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.primary),
            const SizedBox(width: 8),
            AppText(title),
          ],
        ),
        content: AppText(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: AppText(buttonText ?? s.ok),
          ),
        ],
      );
    },
  );
}

/// Shows a non-dismissible localized loading dialog.
void showLoadingDialog({required BuildContext context, String? message}) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final s = S.of(ctx);
      return PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              AppText(message ?? s.loading),
            ],
          ),
        ),
      );
    },
  );
}

/// Hides the active loading dialog.
void hideLoadingDialog(BuildContext context) {
  Navigator.of(context).pop();
}

/// Shows a localized confirmation dialog for deleting a named item.
Future<bool?> showDeleteConfirmDialog({
  required BuildContext context,
  required String itemName,
  String? additionalWarning,
}) async {
  final s = S.of(context);
  return showConfirmDialog(
    context: context,
    title: s.confirmDelete,
    message:
        '${s.deleteItemConfirmation(itemName)}'
        '${additionalWarning != null ? '\n\n$additionalWarning' : ''}'
        '\n\n${s.cannotUndo}',
    confirmText: s.delete,
    isDangerous: true,
  );
}
