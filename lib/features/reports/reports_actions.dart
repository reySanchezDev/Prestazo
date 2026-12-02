part of 'reports_screen.dart';

// This extension is the same State implementation split across a library part.

/// Report sharing and date selection actions.
extension _ReportsActions on _ReportsScreenState {
  Future<void> _shareReport() async {
    final pdfService = ref.read(pdfGeneratorServiceProvider);
    final settings = ref.read(appSettingsProvider).value;
    final locale = Localizations.localeOf(context);

    if (settings == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: AppText(
            S.of(context).genericError(S.of(context).configNotLoaded),
          ),
        ),
      );
      return;
    }

    try {
      final currencyService = ref.read(currencyServiceProvider).value;

      if (_selectedTab == 0) {
        // Earnings Report
        if (_paymentsDetail.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: AppText(S.of(context).noPaymentDataForReport)),
          );
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(S.of(context).generatingEarningsReport)),
        );

        // Calculate aggregated totals using multi-currency normalization
        double? aggregatedTotalEarnings;
        double? aggregatedTotalPrincipal;
        double? aggregatedTotalCollected;
        String? displayCurrencySymbol;

        if (currencyService != null) {
          final context = await currencyService.getContext();
          displayCurrencySymbol = context.displayCurrency.symbol;

          // Aggregate earnings (interest + mora) by currency
          final earningsByCurrency = <String, double>{};
          final principalByCurrency = <String, double>{};

          for (final row in _paymentsDetail) {
            final currency =
                row['currency_code'] as String? ?? settings.baseCurrency;
            final interest = (row['interest_paid'] as num?)?.toDouble() ?? 0;
            final mora = (row['mora_paid'] as num?)?.toDouble() ?? 0;
            final principal = (row['principal_paid'] as num?)?.toDouble() ?? 0;

            earningsByCurrency[currency] =
                (earningsByCurrency[currency] ?? 0) + interest + mora;
            principalByCurrency[currency] =
                (principalByCurrency[currency] ?? 0) + principal;
          }

          aggregatedTotalEarnings = await currencyService
              .aggregateMultiCurrencyToDisplay(earningsByCurrency, context);
          aggregatedTotalPrincipal = await currencyService
              .aggregateMultiCurrencyToDisplay(principalByCurrency, context);
          aggregatedTotalCollected =
              aggregatedTotalEarnings + aggregatedTotalPrincipal;
        }

        await pdfService.generateEarningsReport(
          startDate: _startDate,
          endDate: _endDate,
          paymentsData: _paymentsDetail,
          settings: settings,
          locale: locale,
          currencySymbol:
              displayCurrencySymbol ??
              ref.read(currencyProvider).symbol ??
              ref.read(currencyProvider).code,
          aggregatedTotalEarnings: aggregatedTotalEarnings,
          aggregatedTotalPrincipal: aggregatedTotalPrincipal,
          aggregatedTotalCollected: aggregatedTotalCollected,
        );
      } else {
        // Consolidated Active Loans Report
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(S.of(context).generatingConsolidatedReport),
          ),
        );

        final loanRepo = ref.read(loanRepositoryProvider);
        final loansData = await loanRepo.getConsolidatedActiveLoans();

        if (!mounted) return;

        if (loansData.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: AppText(S.of(context).noActiveLoansForReport)),
          );
          return;
        }

        // Calculate aggregated totals using multi-currency normalization
        double? aggregatedTotalOriginal;
        double? aggregatedTotalBalance;
        String? displayCurrencySymbol;
        String? baseCurrencyCode;
        double? totalInBaseCurrency;
        Map<String, double>? originalByCurrency;
        Map<String, double>? balanceByCurrency;

        if (currencyService != null) {
          final context = await currencyService.getContext();
          displayCurrencySymbol = context.displayCurrency.symbol;
          baseCurrencyCode = context.baseCurrency.code;

          // Aggregate by currency
          originalByCurrency = <String, double>{};
          balanceByCurrency = <String, double>{};

          for (final row in loansData) {
            final currency =
                row['currency_code'] as String? ?? settings.baseCurrency;
            final original = (row['principal_original'] as num).toDouble();
            final balance = (row['principal_balance'] as num).toDouble();

            originalByCurrency[currency] =
                (originalByCurrency[currency] ?? 0) + original;
            balanceByCurrency[currency] =
                (balanceByCurrency[currency] ?? 0) + balance;
          }

          // Calculate total in base currency (before display conversion)
          totalInBaseCurrency = await currencyService
              .aggregateMultiCurrencyToBase(balanceByCurrency, context);

          aggregatedTotalOriginal = await currencyService
              .aggregateMultiCurrencyToDisplay(originalByCurrency, context);
          aggregatedTotalBalance = await currencyService
              .aggregateMultiCurrencyToDisplay(balanceByCurrency, context);
        }

        await pdfService.generateConsolidatedActiveLoansReport(
          loansData: loansData,
          settings: settings,
          locale: locale,
          currencySymbol:
              displayCurrencySymbol ??
              ref.read(currencyProvider).symbol ??
              ref.read(currencyProvider).code,
          aggregatedTotalOriginal: aggregatedTotalOriginal,
          aggregatedTotalBalance: aggregatedTotalBalance,
          totalsByCurrencyOriginal: originalByCurrency,
          totalsByCurrencyBalance: balanceByCurrency,
          baseCurrencyCode: baseCurrencyCode,
          totalInBaseCurrency: totalInBaseCurrency,
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText(S.of(context).errorGeneratingReport(e.toString())),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _selectDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      _updateState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          // Force end of day for the selected date to ensure inclusive coverage
          // Although DatePicker picks 00:00, our local logic will use day/month/year
          // BUT when generating report, we pass this _endDate.
          // PdfGenerator displays just the date.
          // BUT internal loading logic (_loadRealizedEarnings) does adjustment.
          // We should keep _endDate as is (midnight) or user confusion might occur if they pick same day.
          _endDate = picked;
        }
      });
    }
  }
}
