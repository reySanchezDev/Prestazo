part of 'currency_differential_report_screen.dart';

// Data object fields are intentionally public because report consumers serialize them.

/// Provider for the currency differential report.
final differentialReportProvider = FutureProvider<List<DifferentialReportItem>>(
  (ref) async {
    final loanRepo = ref.watch(loanRepositoryProvider);
    final currencyService = await ref.watch(currencyServiceProvider.future);
    final baseCurrency =
        ref.watch(appSettingsProvider).value?.baseCurrency ?? 'NIO';
    final items = <DifferentialReportItem>[];

    for (final loan in await loanRepo.getActiveLoans()) {
      final contractRate = loan.appliedExchangeRate;
      if (contractRate == null ||
          contractRate <= 0 ||
          loan.currencyCode == baseCurrency) {
        continue;
      }
      final currentRate = await currencyService.getPaymentRate(
        loan.currencyCode,
        baseCurrency,
      );
      final originalValueBase = loan.principalBalance * contractRate;
      final currentValueBase = loan.principalBalance * currentRate;
      final differential = currentValueBase - originalValueBase;
      if (differential.abs() <= 0.01) continue;
      items.add(
        DifferentialReportItem(
          loanId: loan.loanId,
          loanNumber: loan.loanNumber ?? loan.loanId.substring(0, 8),
          currency: loan.currencyCode,
          baseCurrency: baseCurrency,
          principalBalance: loan.principalBalance,
          contractRate: contractRate,
          currentRate: currentRate,
          originalValueBase: originalValueBase,
          currentValueBase: currentValueBase,
          differential: differential,
        ),
      );
    }
    return items;
  },
);

/// Data item displayed in the currency differential report.
class DifferentialReportItem {
  /// Creates a report item.
  DifferentialReportItem({
    required this.loanId,
    required this.loanNumber,
    required this.currency,
    required this.baseCurrency,
    required this.principalBalance,
    required this.contractRate,
    required this.currentRate,
    required this.originalValueBase,
    required this.currentValueBase,
    required this.differential,
  });

  /// Loan identifier.
  final String loanId;

  /// Human-readable loan number.
  final String loanNumber;

  /// Original loan currency code.
  final String currency;

  /// Base currency used for comparison.
  final String baseCurrency;

  /// Outstanding principal in the original currency.
  final double principalBalance;

  /// Exchange rate stored on the loan.
  final double contractRate;

  /// Current exchange rate.
  final double currentRate;

  /// Principal converted using the contract rate.
  final double originalValueBase;

  /// Principal converted using the current rate.
  final double currentValueBase;

  /// Difference between current and original base values.
  final double differential;

  /// Whether the difference represents a gain.
  bool get isGain => differential > 0;
}
