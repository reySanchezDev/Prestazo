import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/payment_frequency.dart';
import 'package:prestamos_app/data/providers/payment_frequency_provider.dart';
import 'package:uuid/uuid.dart';

part 'payment_frequency_dialog.dart';

/// Pantalla para visualizar y gestionar las frecuencias de pago.
class PaymentFrequenciesScreen extends ConsumerWidget {
  /// Crea una instancia de [PaymentFrequenciesScreen].
  const PaymentFrequenciesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frequenciesAsync = ref.watch(paymentFrequenciesProvider);

    return Scaffold(
      appBar: AppBar(title: AppText(S.of(context).paymentFrequencies)),
      body: frequenciesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: AppText(S.of(context).genericError('$error'))),
        data: (frequencies) {
          if (frequencies.isEmpty) {
            return Center(
              child: AppText(S.of(context).noFrequenciesFoundMessage),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: frequencies.length,
            itemBuilder: (context, index) {
              final frequency = frequencies[index];
              return _FrequencyCard(frequency: frequency);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFrequencyDialog(context),
        label: AppText(
          S.of(context).newFrequency,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        icon: const Icon(Icons.add_rounded),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _showFrequencyDialog(
    BuildContext context, {
    PaymentFrequency? frequency,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) => _FrequencyDialog(frequency: frequency),
    );
  }
}

class _FrequencyCard extends ConsumerWidget {
  const _FrequencyCard({required this.frequency});
  final PaymentFrequency frequency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDefault = frequency.isDefault;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isDefault
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.surfaceVariant,
          child: Icon(
            Icons.calendar_today,
            color: isDefault
                ? AppColors.primary
                : Theme.of(context).colorScheme.onSurfaceVariant,
            size: 20,
          ),
        ),
        title: AppText(frequency.name, style: AppTypography.titleMedium),
        subtitle: AppText(
          '${frequency.daysInterval} ${S.of(context).daysInterval} â€¢ ${frequency.isActive ? S.of(context).activeFrequency : S.of(context).inactiveFrequency}',
          style: AppTypography.bodySmall.copyWith(
            color: frequency.isActive ? null : AppColors.danger,
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleMenuAction(context, ref, value),
          itemBuilder: (context) {
            return [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(Icons.edit, size: 20),
                    const SizedBox(width: 8),
                    AppText(S.of(context).edit),
                  ],
                ),
              ),
              if (!isDefault)
                PopupMenuItem(
                  value: 'toggle_active',
                  child: Row(
                    children: [
                      Icon(
                        frequency.isActive
                            ? Icons.visibility_off
                            : Icons.visibility,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      AppText(
                        frequency.isActive
                            ? S.of(context).deactivateFrequencyConfirm
                            : S.of(context).activeFrequency,
                      ),
                    ],
                  ),
                ),
              if (!isDefault)
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete,
                        color: AppColors.danger,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      AppText(
                        S.of(context).delete,
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    ],
                  ),
                ),
            ];
          },
        ),
      ),
    );
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    WidgetRef ref,
    String value,
  ) async {
    final notifier = ref.read(paymentFrequenciesProvider.notifier);

    switch (value) {
      case 'edit':
        await showDialog<void>(
          context: context,
          builder: (context) => _FrequencyDialog(frequency: frequency),
        );
      case 'toggle_active':
        if (frequency.isActive) {
          // Check if used before deactivating
          final isUsed = await ref
              .read(paymentFrequencyRepositoryProvider)
              .isUsedByActiveLoan(frequency.id);
          if (isUsed && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: AppText(S.of(context).validationFrequencyInUse),
              ),
            );
            return;
          }
        }
        await notifier.updateFrequency(
          frequency.copyWith(isActive: !frequency.isActive),
        );
      case 'delete':
        // Check if used before deleting
        final isUsed = await ref
            .read(paymentFrequencyRepositoryProvider)
            .isUsedByActiveLoan(frequency.id);
        if (isUsed && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: AppText(S.of(context).validationFrequencyInUse)),
          );
          return;
        }
        if (context.mounted) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: AppText(S.of(context).deleteFrequencyConfirm),
              content: AppText(S.of(context).confirmDelete),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: AppText(S.of(context).cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: AppText(S.of(context).delete),
                ),
              ],
            ),
          );
          if (confirm ?? false) {
            await notifier.delete(frequency.id);
          }
        }
    }
  }
}
