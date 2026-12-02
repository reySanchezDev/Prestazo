part of 'payment_form_screen.dart';

extension _PaymentFormType on _PaymentFormScreenState {
  Widget _buildPaymentTypeSelector() {
    // Use pre-calculated state values from _recalculateDebt
    final l10n = S.of(context);

    // For Level Installment loans: disable MIXED, INTEREST, PRINCIPAL
    // Keep CANCEL and RECOVERY enabled
    final disableStandardTypes = _isLevelInstallmentLoan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(l10n.paymentType, style: AppTypography.labelMedium),

        // Show Plan Installment indicator for Level Installment loans
        if (_isLevelInstallmentLoan) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.info_outline, size: 14, color: AppColors.info),
                const SizedBox(width: 4),
                AppText(
                  l10n.planInstallmentMode,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.info,
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: AppText(l10n.paymentTypeMixed),
              selected: _declaredType == 'MIXED',
              // Disable for Level Installment but auto-select MIXED internally
              onSelected: disableStandardTypes
                  ? null
                  : (_) {
                      _updateState(() {
                        _declaredType = 'MIXED';
                        _amountController.clear();
                      });
                      _recalculateDebt();
                      _calculateAllocation();
                    },
            ),
            ChoiceChip(
              label: AppText(l10n.typeInterest),
              selected: _declaredType == 'INTEREST',
              onSelected: disableStandardTypes
                  ? null
                  : (_) {
                      // Calculate explicitly to ensure UI update
                      final result = InterestCalculationService.instance
                          .calculateTotalDebt(
                            loan: _selectedLoan!,
                            pendingCycles: _pendingCycles,
                            paymentDate: _paymentDate,
                            paymentType: 'INTEREST', // Force type
                            dailyAccrualEnabled: _dailyAccrualEnabled,
                          );

                      _updateState(() {
                        _declaredType = 'INTEREST';

                        _calculatedPartialInterest =
                            result.proportionalInterest;
                        _calculatedTotalDebt = result.totalDebt;

                        // Set text explicitly with auto-conversion
                        final converted = _convertAmountIfNeeded(
                          result.totalPendingInterest,
                        );
                        _amountController.text = _formatMoney(converted);
                      });
                      _calculateAllocation();
                    },
            ),
            ChoiceChip(
              label: AppText(l10n.typePrincipal),
              selected: _declaredType == 'PRINCIPAL',
              onSelected: disableStandardTypes
                  ? null
                  : (_) {
                      final result = InterestCalculationService.instance
                          .calculateTotalDebt(
                            loan: _selectedLoan!,
                            pendingCycles: _pendingCycles,
                            paymentDate: _paymentDate,
                            paymentType: 'PRINCIPAL',
                            dailyAccrualEnabled: _dailyAccrualEnabled,
                          );

                      _updateState(() {
                        _declaredType = 'PRINCIPAL';

                        _calculatedPartialInterest =
                            result.proportionalInterest;
                        _calculatedTotalDebt = result.totalDebt;

                        // Auto-convert principal if needed
                        final converted = _convertAmountIfNeeded(
                          result.principalBalance,
                        );
                        _amountController.text = _formatMoney(converted);
                      });
                      _calculateAllocation();
                    },
            ),
            // CANCEL - Always enabled
            ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 16),
                  const SizedBox(width: 4),
                  AppText(l10n.typeCancel),
                ],
              ),
              selected: _declaredType == 'CANCEL',
              selectedColor: AppColors.success.withValues(alpha: 0.2),
              onSelected: (_) {
                // DEBUG: Trace Cancel calculation
                debugPrint(
                  'CANCEL_PRESSED: _pendingCycles.length=${_pendingCycles.length}',
                );
                for (final c in _pendingCycles) {
                  debugPrint(
                    '  Cycle ${c.cycleNumber}: interestPending=${c.interestPending}, dueDate=${c.dueDate}',
                  );
                }

                final result = InterestCalculationService.instance
                    .calculateTotalDebt(
                      loan: _selectedLoan!,
                      pendingCycles: _pendingCycles,
                      paymentDate: _paymentDate,
                      paymentType: 'CANCEL', // Force type
                      dailyAccrualEnabled: _dailyAccrualEnabled,
                    );

                debugPrint(
                  'CANCEL_RESULT: totalDebt=${result.totalDebt}, overdueInterest=${result.overdueInterest}, currentCycleInterest=${result.currentCycleInterest}',
                );

                _updateState(() {
                  _declaredType = 'CANCEL';
                  _calculatedPartialInterest = result.proportionalInterest;
                  _calculatedTotalDebt = result.totalDebt;

                  // Auto-convert total debt
                  final converted = _convertAmountIfNeeded(result.totalDebt);
                  _amountController.text = _formatMoney(converted);
                });
                _calculateAllocation();
              },
            ),
            // RECOVERY - Always enabled
            ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.handshake, size: 16),
                  const SizedBox(width: 4),
                  AppText(l10n.paymentTypeRecovery),
                ],
              ),
              selected: _declaredType == 'RECOVERY',
              selectedColor: AppColors.info.withValues(alpha: 0.2),
              onSelected: (_) {
                if (_selectedLoan != null) {
                  _updateState(() {
                    _declaredType = 'RECOVERY';
                    // For Recovery, we only pay principal

                    _calculatedPartialInterest = 0;
                    _calculatedTotalDebt = _selectedLoan!.principalBalance;

                    // Auto-convert principal balance
                    final converted = _convertAmountIfNeeded(
                      _selectedLoan!.principalBalance,
                    );
                    _amountController.text = _formatMoney(converted);
                  });
                  _calculateAllocation();
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}
