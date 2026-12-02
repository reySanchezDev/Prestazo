part of 'loan_detail_screen.dart';

/// Main loan detail view.
extension _LoanDetailView on _LoanDetailScreenState {
  Widget _buildLoanDetailView(BuildContext context) {
    final loanAsync = ref.watch(loanByIdProvider(widget.loanId));

    return Scaffold(
      appBar: AppBar(
        title: AppText(S.of(context).loanDetail),
        actions: [
          // Share button moved to summary card

          // Actions removed from here
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref
                ..invalidate(loanByIdProvider(widget.loanId))
                ..invalidate(billingCyclesByLoanProvider(widget.loanId))
                ..invalidate(paymentsByLoanProvider(widget.loanId));
            },
          ),
        ],
      ),
      body: loanAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) =>
            Center(child: AppText(S.of(context).genericError(e.toString()))),
        data: (loan) {
          if (loan == null) {
            return Center(child: AppText(S.of(context).loanNotFound));
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref
                ..invalidate(loanByIdProvider(widget.loanId))
                ..invalidate(billingCyclesByLoanProvider(widget.loanId))
                ..invalidate(paymentsByLoanProvider(widget.loanId));
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Loan summary card
                _buildSummaryCard(loan),
                const SizedBox(height: 16),

                // Quick action
                AppButton(
                  label: S.of(context).registerPayment,
                  icon: Icons.payment,
                  isFullWidth: true,
                  onPressed: () {
                    // Navigate to payment form if loan is active
                    if (loan.status == 'ACTIVE' || loan.status == 'IN_MORA') {
                      context.pushNamed(
                        'new-payment',
                        extra: {
                          'loanId': loan.loanId,
                          'customerId': loan.customerId,
                        },
                      );
                    }
                  },
                ),
                const SizedBox(height: 24),

                // Billing cycles section
                AppText(
                  S.of(context).billingCycles,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 12),
                _BillingCyclesList(loanId: widget.loanId),

                const SizedBox(height: 24),

                // Payments section
                AppText(
                  S.of(context).paymentHistory,
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 12),
                _PaymentsList(loanId: widget.loanId),
              ],
            ),
          );
        },
      ),
    );
  }
}
