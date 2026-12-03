import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/models/app_settings.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:prestamos_app/features/settings/currency_selection_screen.dart';

part 'monetary_settings_view.dart';
part 'monetary_settings_base_section.dart';

/// Pantalla de configuración monetaria.
class MonetarySettingsScreen extends ConsumerStatefulWidget {
  /// Crea una instancia de [MonetarySettingsScreen].
  const MonetarySettingsScreen({super.key});

  @override
  ConsumerState<MonetarySettingsScreen> createState() =>
      _MonetarySettingsScreenState();
}

class _MonetarySettingsScreenState
    extends ConsumerState<MonetarySettingsScreen> {
  void _updateState(VoidCallback callback) {
    if (mounted) setState(callback);
  }

  final _capitalController = TextEditingController();
  bool _validateCapital = true;
  bool _snapshotPolicy = false; // "Allow manual rate override"
  double _availableCapital = 0;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await ref.read(appSettingsProvider.future);
    setState(() {
      _availableCapital = settings.availableCapital;
      _validateCapital = settings.validateCapital;
      _snapshotPolicy = settings.allowManualExchangeRate;
      if (_availableCapital > 0) {
        _capitalController.text = _availableCapital.toStringAsFixed(2);
      } else {
        _capitalController.clear();
      }
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.updateSetting(key, value);
    ref.invalidate(appSettingsProvider);
  }

  @override
  void dispose() {
    _capitalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _buildMonetaryView(context);

  Widget _buildInfoButton({
    required String title,
    required String func,
    required String affects,
    required String example,
  }) {
    return InkWell(
      onTap: () => _showHelpDialog(title, func, affects, example),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          Icons.info_outline,
          size: 20,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  void _showHelpDialog(
    String title,
    String func,
    String affects,
    String example,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(child: AppText(title, style: AppTypography.titleMedium)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHelpSection(S.of(context).helpFunc, func),
              const SizedBox(height: 12),
              _buildHelpSection(S.of(context).helpAffects, affects),
              if (example != '---') ...[
                const SizedBox(height: 12),
                _buildHelpSection(S.of(context).helpExample, example),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: AppText(S.of(context).close),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpSection(String label, String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label.toUpperCase(),
          style: AppTypography.labelSmall.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        AppText(text, style: AppTypography.bodyMedium),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: AppText(
        title.toUpperCase(),
        style: AppTypography.labelSmall.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Future<void> _handleBaseCurrencyChange(
    BuildContext context,
    String oldCurrency,
    String newCurrency,
  ) async {
    // Show confirmation and existing conversion logic
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: AppText(S.of(context).baseCurrencyChanged),
        content: AppText(S.of(context).capitalWillBeRecalculated),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: AppText(S.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: AppText(S.of(context).confirm),
          ),
        ],
      ),
    );

    if ((confirm ?? false) && context.mounted) {
      try {
        // Calculate new capital
        final currencyService = await ref.read(currencyServiceProvider.future);
        final rate = await currencyService.getCurrentRate(
          oldCurrency,
          newCurrency,
        );

        if (rate > 0) {
          final currentCapital = _availableCapital;
          final newCapital = currentCapital * rate;

          await _saveSetting('base_currency', newCurrency);
          await _saveSetting('available_capital', newCapital);

          setState(() {
            _availableCapital = newCapital;
            if (newCapital > 0) {
              _capitalController.text = newCapital.toStringAsFixed(2);
            } else {
              _capitalController.clear();
            }
          });

          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: AppText(
                  '${S.of(context).capitalConverted}: ${CurrencyUtils.formatAmount(currentCapital, currencyCode: oldCurrency)} $oldCurrency -> ${CurrencyUtils.formatAmount(newCapital, currencyCode: newCurrency)} $newCurrency',
                ),
              ),
            );
          }
        }
      } on Exception catch (_) {
        await _saveSetting('base_currency', newCurrency);
      }
      ref.invalidate(appSettingsProvider);
    }
  }

  Future<void> _updateReportCurrency(
    BuildContext context,
    String newCurrency,
  ) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.updateSetting('report_currency', newCurrency);
    ref.invalidate(appSettingsProvider);
    ref.read(refreshTriggerProvider.notifier).state++;

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(S.of(context).currencyUpdated)));
    }
  }

  /// Validates if an exchange rate exists for today between source and target
  Future<bool> _validateRateAndBlock(
    BuildContext context,
    String source,
    String target,
  ) async {
    if (source == target) return true;

    final service = await ref.read(currencyServiceProvider.future);
    final hasRate = await service.hasRateForToday(source, target);

    if (!hasRate && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.warning_amber, color: AppColors.warningDark),
              const SizedBox(width: 8),
              // Using existing general error title or validations title
              AppText(S.of(context).validations),
            ],
          ),
          content: AppText(S.of(context).noExchangeRateToday),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: AppText(S.of(context).understood),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/settings/exchange-rates');
              },
              child: AppText(S.of(context).goToExchangeRates),
            ),
          ],
        ),
      );
      return false;
    }
    return true;
  }
}
