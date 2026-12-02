import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/providers/providers.dart';
import 'package:sealed_currencies/sealed_currencies.dart';

/// Modal de calculadora de divisas para convertir montos entre diferentes monedas.
class CurrencyCalculatorModal extends ConsumerStatefulWidget {
  /// Crea una instancia de [CurrencyCalculatorModal].
  const CurrencyCalculatorModal({
    required this.initialSourceCurrency,
    required this.initialTargetCurrency,
    required this.onTakeAmount,
    super.key,
    this.initialAmount,
  });

  /// Código de la moneda de origen inicial.
  final String initialSourceCurrency;

  /// Código de la moneda de destino inicial.
  final String initialTargetCurrency;

  /// Monto inicial opcional para la calculadora.
  final double? initialAmount;

  /// Callback que se ejecuta al confirmar el monto calculado.
  /// Proporciona el resultado, la moneda y la tasa de cambio utilizada.
  final void Function(double result, String currency, double rate) onTakeAmount;

  @override
  ConsumerState<CurrencyCalculatorModal> createState() =>
      _CurrencyCalculatorModalState();
}

class _CurrencyCalculatorModalState
    extends ConsumerState<CurrencyCalculatorModal> {
  late String _sourceCurrency;
  late String _targetCurrency;
  final _amountController = TextEditingController();
  final _manualRateController = TextEditingController();
  double _calculatedResult = 0;
  bool _isLoadingRate = false;

  @override
  void initState() {
    super.initState();
    _sourceCurrency = widget.initialSourceCurrency;
    _targetCurrency = widget.initialTargetCurrency;
    if (widget.initialAmount != null) {
      _amountController.text = widget.initialAmount!.toStringAsFixed(2);
    }
    _loadRate();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _manualRateController.dispose();
    super.dispose();
  }

  Future<void> _loadRate() async {
    if (_sourceCurrency == _targetCurrency) {
      setState(() {
        _manualRateController.text = '1.0000';
      });
      _calculate();
      return;
    }

    setState(() => _isLoadingRate = true);
    try {
      final service = ref.read(currencyServiceProvider);
      // Try to get disbursement rate (Sell Rate usually)
      if (service.hasValue) {
        final rate = await service.requireValue.getDisbursementRate(
          _sourceCurrency,
          _targetCurrency,
        );
        setState(() {
          _manualRateController.text = rate.toStringAsFixed(4);
        });
      }
    } on Exception catch (_) {
      // Ignore error loading rate
    } finally {
      if (mounted) setState(() => _isLoadingRate = false);
      _calculate();
    }
  }

  void _calculate() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final rate = double.tryParse(_manualRateController.text) ?? 0;
    setState(() {
      _calculatedResult = amount * rate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);
    final targetFiat = FiatCurrency.maybeFromCode(_targetCurrency);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                l10n.currencyCalculator,
                variant: TextVariant.titleMedium,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: '${l10n.paymentAmount} ($_sourceCurrency)',
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => _calculate(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCurrencyPicker(
                  label: l10n.from,
                  value: _sourceCurrency,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _sourceCurrency = val);
                      _loadRate();
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          Center(
            child: Icon(
              Icons.arrow_downward,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: l10n.exchangeRate,
                  controller: _manualRateController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => _calculate(),
                  suffix: _isLoadingRate
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCurrencyPicker(
                  label: l10n.to,
                  value: _targetCurrency,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _targetCurrency = val);
                      _loadRate();
                    }
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                AppText(l10n.estimatedResult, variant: TextVariant.labelMedium),
                const SizedBox(height: 8),
                AppText(
                  _calculatedResult.toStringAsFixed(2),
                  variant: TextVariant.headlineMedium,
                  style: AppTypography.headlineMedium.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                AppText(
                  targetFiat?.name ?? _targetCurrency,
                  variant: TextVariant.bodySmall,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          ElevatedButton.icon(
            onPressed: () {
              final rate = double.tryParse(_manualRateController.text) ?? 1;
              widget.onTakeAmount(_calculatedResult, _targetCurrency, rate);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.check),
            label: AppText(l10n.useAmount),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyPicker({
    required String label,
    required String value,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(label, variant: TextVariant.labelMedium),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: FiatCurrency.list.any((c) => c.code == value)
              ? value
              : null,
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          items: [
            ...FiatCurrency.list.map(
              (currency) => DropdownMenuItem(
                value: currency.code,
                child: AppText(
                  '${currency.code} - ${currency.name}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }
}
