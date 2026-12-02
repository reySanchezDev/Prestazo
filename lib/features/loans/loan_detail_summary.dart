part of 'loan_detail_screen.dart';

/// Loan summary section.
extension _LoanDetailSummary on _LoanDetailScreenState {
  Widget _buildSummaryCard(Loan loan) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Loan Number, Capital, Status
          // Row 1: Header (Loan Number + Status)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (loan.loanNumber != null)
                Expanded(
                  child: AppText(
                    '${S.of(context).loanNumber}${loan.loanNumber}',
                    style: AppTypography.titleMedium.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              StatusBadge(status: loan.status),
            ],
          ),

          const SizedBox(height: 16),

          // Row 2: Capital Data
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                S.of(context).originalCapital,
                style: AppTypography.labelMedium,
              ),
              const SizedBox(height: 4),
              MoneyDisplay(
                amount: loan.principalOriginal,
                size: MoneyDisplaySize.large,
                currencySymbol: CurrencyUtils.getCurrencySymbol(
                  loan.currencyCode,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Row 2: Actions (Moved down to prevent distortion)
          if (loan.status == 'ACTIVE' || loan.status == 'IN_MORA')
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                // Share Statement
                IconButton(
                  icon: Icon(
                    Icons.ios_share_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                  tooltip: S.of(context).loanStatement,
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.tertiary.withValues(alpha: 0.1),
                    padding: const EdgeInsets.all(8),
                  ),
                  onPressed: () => _shareStatement(context, ref, loan.loanId),
                ),
                // Disbursement Receipt
                IconButton(
                  icon: Icon(
                    Icons.receipt_long,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  tooltip: S.of(context).disbursementReceiptTooltip,
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
                    padding: const EdgeInsets.all(8),
                  ),
                  onPressed: () =>
                      _shareDisbursementReceipt(context, ref, loan.loanId),
                ),
                // Edit
                IconButton(
                  icon: Icon(
                    Icons.edit,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  tooltip: S.of(context).editTooltip,
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                    padding: const EdgeInsets.all(8),
                  ),
                  onPressed: () => _handleEditLoan(context, ref, loan.loanId),
                ),
                // Delete
                IconButton(
                  icon: Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  tooltip: S.of(context).deleteTooltip,
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.error.withValues(alpha: 0.1),
                    padding: const EdgeInsets.all(8),
                  ),
                  onPressed: () =>
                      _showDeleteConfirmation(context, ref, loan.loanId),
                ),
              ],
            ),
          const Divider(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              MoneyLabel(
                label: S.of(context).capitalBalance,
                amount: loan.principalBalance,
                currencySymbol: CurrencyUtils.getCurrencySymbol(
                  loan.currencyCode,
                ),
              ),
              _PendingInterestLabel(
                loanId: loan.loanId,
                currencySymbol: CurrencyUtils.getCurrencySymbol(
                  loan.currencyCode,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    '${S.of(context).rate} ${loan.rateUnit == 'MONTHLY' ? S.of(context).monthly : S.of(context).otherFreq}',
                    style: AppTypography.labelSmall,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    '${loan.monthlyInterestRate.toStringAsFixed(2)}%',
                    style: AppTypography.titleMedium,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    S.of(context).disbursement,
                    style: AppTypography.labelSmall,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    _formatDate(loan.disbursementDate),
                    style: AppTypography.titleMedium,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat.yMd(
      Localizations.localeOf(context).toString(),
    ).format(date);
  }
}
