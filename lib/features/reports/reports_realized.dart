part of 'reports_screen.dart';

/// Realized earnings widgets.
extension _ReportsRealized on _ReportsScreenState {
  Widget _buildRealizedTab() {
    final settings = ref.watch(appSettingsProvider).value;
    if (settings == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final reportCode = settings.reportCurrency;
    final symbol = FiatCurrency.maybeFromCode(reportCode)?.symbol ?? reportCode;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Report Header with title and actions
          Row(
            children: [
              Expanded(
                child: AppText(
                  S.of(context).realizedEarnings,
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
                onPressed: _loadRealizedEarnings,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Filter Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  S.of(context).dateRange,
                  style: AppTypography.labelMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: AppText(
                          '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                        ),
                        onPressed: () => _selectDate(true),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: AppText(S.of(context).to),
                    ),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: AppText(
                          '${_endDate.day}/${_endDate.month}/${_endDate.year}',
                        ),
                        onPressed: () => _selectDate(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: S.of(context).search,
                    onPressed: _loadRealizedEarnings,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Result Card
          if (_isLoadingRealized)
            const Center(child: CircularProgressIndicator())
          else ...[
            AppCard(
              backgroundColor:
                  (Theme.of(context).brightness == Brightness.dark
                          ? AppColors.successDark
                          : AppColors.success)
                      .withValues(alpha: 0.1),
              child: Column(
                children: [
                  AppText(
                    S.of(context).totalEarningsInterestLateFees,
                    style: AppTypography.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  MoneyDisplay(
                    amount: _realizedTotal,
                    size: MoneyDisplaySize.large,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.successDark
                        : AppColors.success,
                    currencySymbol: symbol,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    '${_paymentsDetail.length} ${S.of(context).paymentsInRange}',
                    style: AppTypography.labelSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Detailed breakdown
            if (_paymentsDetail.isNotEmpty) ...[
              AppText(
                S.of(context).paymentBreakdown,
                style: AppTypography.titleMedium,
              ),
              const SizedBox(height: 8),
              ..._paymentsDetail.take(20).map(_buildPaymentDetailCard),
              if (_paymentsDetail.length > 20)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: AppText(
                    '... ${S.of(context).and} ${_paymentsDetail.length - 20} ${S.of(context).morePayments}',
                    style: AppTypography.labelSmall,
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentDetailCard(Map<String, dynamic> payment) {
    final settings = ref.read(appSettingsProvider).value;
    final date = DateTime.parse(payment['created_at'] as String);

    // Get raw amounts (NO conversion - show in loan's original currency)
    final amount = (payment['amount'] as num?)?.toDouble() ?? 0.0;
    final interestPaid = (payment['interest_paid'] as num?)?.toDouble() ?? 0;

    // Use the LOAN'S currency, not the report currency
    final loanCurrencyCode =
        payment['currency_code'] as String? ?? settings?.baseCurrency ?? '';
    final symbol =
        FiatCurrency.maybeFromCode(loanCurrencyCode)?.symbol ??
        loanCurrencyCode;

    final customerName =
        (payment['customer_name'] as String?) ?? S.of(context).notProvided;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(customerName, style: AppTypography.titleSmall),
                  Row(
                    children: [
                      AppText(
                        '${date.day}/${date.month}/${date.year} • ${S.of(context).receiptNumber}${payment['receipt_number']?.toString() ?? '---'}',
                        style: AppTypography.labelSmall,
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
                          loanCurrencyCode,
                          style: AppTypography.labelSmall.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MoneyDisplay(
                  amount: amount,
                  size: MoneyDisplaySize.small,
                  currencySymbol: symbol,
                ),
                if (interestPaid > 0)
                  AppText(
                    '${S.of(context).interest}: $symbol ${CurrencyUtils.formatAmount(interestPaid, currencyCode: loanCurrencyCode)}',
                    style: AppTypography.labelSmall.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.successDark
                          : AppColors.success,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
