part of 'payment_form_screen.dart';

extension _PaymentFormLoan on _PaymentFormScreenState {
  Widget _buildLoanSelector() {
    if (_isLoadingLoans) {
      return const Center(child: CircularProgressIndicator());
    }

    final loansAsync = ref.watch(
      activeLoansByCustomerProvider(_selectedCustomer!.customerId),
    );

    return loansAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) =>
          AppCard(child: AppText(S.of(context).genericError('$e'))),
      data: (loans) {
        if (loans.isEmpty) {
          return AppCard(
            child: Column(
              children: [
                Icon(
                  Icons.money_off,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                AppText(
                  S.of(context).noActiveLoans,
                  style: AppTypography.bodyMedium,
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: S.of(context).createLoan,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => context.push(
                    '/customer/${_selectedCustomer!.customerId}/loan/new',
                  ),
                ),
              ],
            ),
          );
        }

        return AppCard(
          title: S.of(context).selectLoan,
          child: Column(
            children: loans
                .map(
                  (loan) => ListTile(
                    title: AppText(
                      '${CurrencyUtils.getCurrencySymbol(loan.currencyCode)} '
                      '${_formatMoney(loan.principalBalance)}',
                    ),
                    subtitle: AppText(
                      '${S.of(context).originalAmount}: '
                      '${CurrencyUtils.getCurrencySymbol(loan.currencyCode)} '
                      '${_formatMoney(loan.principalOriginal)} - '
                      '${loan.monthlyInterestRate.toStringAsFixed(2)}% '
                      '${S.of(context).monthly}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      _updateState(() => _selectedLoan = loan);
                      await _loadPendingCycles(loan.loanId);
                    },
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  Widget _buildSelectedLoanCard() {
    // Use centralized service for consistent calculation across all screens
    final totalPendingInterest =
        InterestCalculationService.calculateOverdueInterest(_pendingCycles);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      S.of(context).selectedLoan,
                      style: AppTypography.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      '${S.of(context).capital}: $_currencySymbol ${_formatMoney(_selectedLoan!.principalBalance)}',
                      style: AppTypography.titleMedium,
                    ),
                    AppText(
                      '${S.of(context).pendingInterest}: $_currencySymbol ${_formatMoney(totalPendingInterest)}',
                      style: AppTypography.bodySmall.copyWith(
                        color: totalPendingInterest > 0
                            ? AppColors.danger
                            : AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _updateState(() {
                  _selectedLoan = null;
                  _pendingCycles = [];
                }),
              ),
            ],
          ),
          if (_pendingCycles.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            AppText(
              S.of(context).pendingCycles,
              style: AppTypography.labelSmall,
            ),
            const SizedBox(height: 4),
            ..._pendingCycles
                .take(3)
                .map(
                  (cycle) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText(
                          '${S.of(context).dueDate} ${cycle.dueDate.day}/${cycle.dueDate.month}/${cycle.dueDate.year}',
                          style: AppTypography.bodySmall.copyWith(
                            color: cycle.isOverdue
                                ? AppColors.danger
                                : Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        AppText(
                          // For Level Installment: show full installment amount
                          // For Traditional: show only interest
                          '$_currencySymbol ${_formatMoney(_isLevelInstallmentLoan ? (cycle.installmentPending ?? cycle.interestPending) : cycle.interestPending)}',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}
