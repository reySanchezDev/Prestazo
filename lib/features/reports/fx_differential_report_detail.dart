part of 'fx_differential_report_screen.dart';

/// Payment detail widgets for the FX differential report.
extension _FxDifferentialReportDetail on _FxDifferentialReportScreenState {
  Widget _buildDetailList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _fxPayments.length,
      itemBuilder: (context, index) {
        final payment = _fxPayments[index];
        return _buildPaymentCard(payment);
      },
    );
  }

  Widget _buildPaymentCard(Map<String, dynamic> payment) {
    final amountPayment =
        ((payment['amount_payment_minor'] as int?) ?? 0) / 100.0;
    final amountLoan = ((payment['amount_loan_minor'] as int?) ?? 0) / 100.0;
    final unapplied = ((payment['unapplied_minor'] as int?) ?? 0) / 100.0;
    final rate = (payment['rate_value_used'] as num?)?.toDouble() ?? 0;
    final paymentCurrency = payment['payment_currency']?.toString() ?? '';
    final loanCurrency = payment['loan_currency']?.toString() ?? '';
    final customerName = payment['customer_name']?.toString() ?? '';
    final loanNumber = payment['loan_number']?.toString() ?? '';

    final paySymbol =
        FiatCurrency.maybeFromCode(paymentCurrency)?.symbol ?? paymentCurrency;
    final loanSymbol =
        FiatCurrency.maybeFromCode(loanCurrency)?.symbol ?? loanCurrency;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Expanded(
                  child: AppText(
                    customerName,
                    style: AppTypography.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: AppText(
                    '+$loanSymbol ${_formatMoney(unapplied)}',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Details row
            Row(
              children: [
                _buildDetailChip(
                  Icons.calendar_today,
                  _formatDate((payment['created_at'] as String?) ?? ''),
                ),
                const SizedBox(width: 8),
                _buildDetailChip(Icons.receipt_long, loanNumber),
              ],
            ),
            const SizedBox(height: 8),

            // Amount conversion row
            Row(
              children: [
                Expanded(
                  child: AppText(
                    '$paySymbol ${_formatMoney(amountPayment)} Ãƒâ€” $rate = $loanSymbol ${_formatMoney(amountLoan)}',
                    style: AppTypography.bodySmall.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        AppText(
          text,
          style: AppTypography.labelSmall.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
