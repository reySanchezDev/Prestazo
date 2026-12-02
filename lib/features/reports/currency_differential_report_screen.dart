import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/utils/currency_utils.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:prestamos_app/data/providers/providers.dart';

part 'currency_differential_report_data.dart';

/// Pantalla para el reporte de diferencial cambiario.
class CurrencyDifferentialReportScreen extends ConsumerWidget {
  /// Crea una instancia de [CurrencyDifferentialReportScreen].
  const CurrencyDifferentialReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(differentialReportProvider);
    final numberFormat = NumberFormat(
      '#,##0.00',
      Localizations.localeOf(context).toString(),
    );

    return Scaffold(
      appBar: AppBar(title: AppText(S.of(context).currencyDifferentialReport)),
      body: reportAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: AppText(S.of(context).genericError(e.toString()))),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.currency_exchange,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  AppText(
                    S.of(context).noDifferentials,
                    style: AppTypography.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    S.of(context).noActiveLoansExchangeRate,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // Calculate totals
          double totalDifferential = 0;
          for (final item in items) {
            totalDifferential += item.differential;
          }
          final baseCurrencySymbol = CurrencyUtils.getCurrencySymbol(
            items.first.baseCurrency,
          );

          return Column(
            children: [
              // Summary card
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: totalDifferential >= 0
                        ? [
                            AppColors.success.withValues(alpha: 0.8),
                            AppColors.success,
                          ]
                        : [
                            AppColors.danger.withValues(alpha: 0.8),
                            AppColors.danger,
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    AppText(
                      totalDifferential >= 0
                          ? S.of(context).exchangeGain
                          : S.of(context).exchangeLoss,
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.onPrimaryMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppText(
                      '$baseCurrencySymbol ${numberFormat.format(totalDifferential.abs())}',
                      style: AppTypography.displaySmall.copyWith(
                        color: AppColors.textOnPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppText(
                      S.of(context).loansWithDifferential(items.length),
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.onPrimaryMuted,
                      ),
                    ),
                  ],
                ),
              ),

              // List of items
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppText(
                                  '${S.of(context).loanNumber}${item.loanNumber}',
                                  style: AppTypography.titleMedium,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.isGain
                                        ? AppColors.success.withValues(
                                            alpha: 0.1,
                                          )
                                        : AppColors.danger.withValues(
                                            alpha: 0.1,
                                          ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: AppText(
                                    '${item.isGain ? '+' : ''}$baseCurrencySymbol '
                                    '${numberFormat.format(item.differential)}',
                                    style: TextStyle(
                                      color: item.isGain
                                          ? AppColors.success
                                          : AppColors.danger,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText(
                                        S.of(context).balanceLabel,
                                        style: AppTypography.labelSmall,
                                      ),
                                      AppText(
                                        '${CurrencyUtils.getCurrencySymbol(item.currency)} '
                                        '${numberFormat.format(item.principalBalance)}',
                                        style: AppTypography.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText(
                                        S.of(context).contractRate,
                                        style: AppTypography.labelSmall,
                                      ),
                                      AppText(
                                        item.contractRate.toStringAsFixed(4),
                                        style: AppTypography.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText(
                                        S.of(context).currentRateShort,
                                        style: AppTypography.labelSmall,
                                      ),
                                      AppText(
                                        item.currentRate.toStringAsFixed(4),
                                        style: AppTypography.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppText(
                                  '${S.of(context).valueAtDisbursement}: '
                                  '${CurrencyUtils.getCurrencySymbol(item.baseCurrency)} '
                                  '${numberFormat.format(item.originalValueBase)}',
                                  style: AppTypography.labelSmall,
                                ),
                                AppText(
                                  '${S.of(context).valueAtCurrent}: '
                                  '${CurrencyUtils.getCurrencySymbol(item.baseCurrency)} '
                                  '${numberFormat.format(item.currentValueBase)}',
                                  style: AppTypography.labelSmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
