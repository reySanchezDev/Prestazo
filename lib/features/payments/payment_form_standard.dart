part of 'payment_form_screen.dart';

extension _PaymentFormStandard on _PaymentFormScreenState {
  Future<void> _submitStandard(double amount, S l10n) async {
    // Use centralized validation service
    final validationService = PaymentValidationService();
    final validation = validationService.validate(
      loan: _selectedLoan!,
      pendingCycles: _pendingCycles,
      amount: amount,
      paymentType: _declaredType,
      paymentDate: _paymentDate,

      dailyAccrualEnabled: _dailyAccrualEnabled,
      enableCapitalRestriction: _enableCapitalRestriction,
      daysBeforeCycleForCapital: _capitalRestrictionDays,
      s: S.of(context),
    );

    if (!validation.isValid) {
      await _showErrorDialog(validation.errorTitle!, validation.errorMessage!);
      return;
    }

    // For excess amount when dailyAccrual is disabled, show warning
    final totalApplicable =
        _toOverdueInterest + _toCurrentInterest + _toPrincipal;

    // Fix: For Level Installment, if Amount matches/is close to Full Installment, allow it.
    // This handles cases where _toCurrentInterest logic might erroneously be 0 due to data flags.
    var skipWarning = false;
    if (_isLevelInstallmentLoan) {
      // Find current pending installment amount
      final currentPending = _pendingCycles
          .firstWhere(
            (c) => c.status != 'PAID' && (c.installmentPending ?? 0) > 0,
            orElse: () => _pendingCycles.first,
          )
          .installmentPending;

      // If user is paying exactly the installment (or close), don't warn
      if (currentPending != null && (amount - currentPending).abs() < 1.0) {
        skipWarning = true;
      }
    }

    final paymentSymbol = CurrencyUtils.getCurrencySymbol(
      _paymentCurrency ?? _selectedLoan!.currencyCode,
    );

    if (!_dailyAccrualEnabled &&
        !skipWarning &&
        amount > totalApplicable + 0.01) {
      if (!mounted) return;
      final proceed = await showConfirmDialog(
        context: context,
        title: S.of(context).warning,
        message:
            '${S.of(context).amountGranted} ($paymentSymbol ${_formatMoney(amount)}) '
            '> ($paymentSymbol ${_formatMoney(totalApplicable)}). '
            '${S.of(context).continueAnywayPrompt}',
        confirmText: S.of(context).continue_,
      );
      if (proceed != true) return;
    }

    // Confirm payment
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: AppText(S.of(context).confirmPaymentTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              '${S.of(context).paymentAmount}: $paymentSymbol ${_formatMoney(amount)}',
            ),
            const SizedBox(height: 8),
            AppText(
              '${S.of(context).customer}: ${_selectedCustomer!.alias ?? _selectedCustomer!.fullName}',
            ),
            const SizedBox(height: 8),
            // Show converted values for clarity is implicit in the breakdown below
            if (_toOverdueInterest > 0)
              AppText(
                'ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ ${S.of(context).toOverdueInterest}: $paymentSymbol '
                '${_formatMoney(_toOverdueInterest)}',
              ),
            if (_toCurrentInterest > 0)
              AppText(
                'ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ ${S.of(context).toCurrentInterest}: $paymentSymbol '
                '${_formatMoney(_toCurrentInterest)}',
              ),
            if (_toPrincipal > 0)
              AppText(
                'ÃƒÂ¢Ã¢â€šÂ¬Ã‚Â¢ ${S.of(context).toPrincipal}: $paymentSymbol '
                '${_formatMoney(_toPrincipal)}',
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: AppText(S.of(context).cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: AppText(S.of(context).confirm),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _executeStandardPayment(amount);
  }
}
