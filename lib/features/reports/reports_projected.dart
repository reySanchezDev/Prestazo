part of 'reports_screen.dart';

/// Projected earnings widgets.
extension _ReportsProjected on _ReportsScreenState {
  Widget _buildProjectedTab() {
    if (_isLoadingProjected) {
      return const Center(child: CircularProgressIndicator());
    }

    final settings = ref.watch(appSettingsProvider).value;
    if (settings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final reportCode = settings.reportCurrency;
    final symbol = FiatCurrency.maybeFromCode(reportCode)?.symbol ?? reportCode;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Report Header with title and actions
          Row(
            children: [
              Expanded(
                child: AppText(
                  S.of(context).projectedEarnings,
                  style: AppTypography.headlineSmall.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.share),
                tooltip: S.of(context).sharePdf,
                onPressed: _shareReport,
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: S.of(context).refresh,
                onPressed: _loadProjectedEarnings,
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            backgroundColor:
                (Theme.of(context).brightness == Brightness.dark
                        ? AppColors.infoDark
                        : AppColors.info)
                    .withValues(alpha: 0.1),
            child: Column(
              children: [
                AppText(
                  S.of(context).projectedMonthlyEarnings,
                  style: AppTypography.titleSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                MoneyDisplay(
                  amount: _projectedTotal,
                  size: MoneyDisplaySize.large,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.infoDark
                      : AppColors.info,
                  currencySymbol: symbol,
                ),
                const SizedBox(height: 4),
                AppText(
                  '${S.of(context).basedOn} ${_activeLoans.length} ${S.of(context).activeLoansLower}',
                  style: AppTypography.labelSmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_activeLoans.isNotEmpty) ...[
            AppText(
              S.of(context).loanDetailByLoan,
              style: AppTypography.titleMedium,
            ),
            const SizedBox(height: 8),
            ..._activeLoans.map((loan) {
              // NO conversion - show in loan's original currency
              final principal = loan.principalBalance;
              final monthlyReturn =
                  loan.principalBalance * (loan.monthlyInterestRate / 100);

              // Use the LOAN'S original currency
              final loanSymbol = CurrencyUtils.getCurrencySymbol(
                loan.currencyCode,
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Row(
                    children: [
                      AppText(
                        '${S.of(context).loan} #${loan.loanNumber ?? '---'}',
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: AppText(
                          loan.currencyCode,
                          style: AppTypography.labelSmall.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AppText('${S.of(context).capital}: '),
                      MoneyDisplay(
                        amount: principal,
                        currencySymbol: loanSymbol,
                      ),
                      AppText(
                        ' @ ${loan.monthlyInterestRate.toStringAsFixed(2)}%',
                      ),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      AppText(
                        S.of(context).returnPerMonth,
                        style: AppTypography.labelSmall,
                      ),
                      MoneyDisplay(
                        amount: monthlyReturn,
                        size: MoneyDisplaySize.small,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.successDark
                            : AppColors.success,
                        currencySymbol: loanSymbol,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ] else ...[
            SizedBox(
              height: 200,
              child: Center(
                child: AppText(
                  S.of(context).noActiveLoans,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
