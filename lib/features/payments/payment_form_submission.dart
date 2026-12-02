part of 'payment_form_screen.dart';

extension _PaymentFormSubmission on _PaymentFormScreenState {
  Future<void> _submitPayment() async {
    final l10n = S.of(context);
    if (!_formKey.currentState!.validate()) return;
    _calculateAllocation();
    if (_selectedLoan == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(l10n.selectALoan)));
      return;
    }
    final amount = double.parse(_amountController.text.replaceAll(',', ''));
    if (_declaredType == 'RECOVERY') {
      await _submitRecovery(amount, l10n);
      return;
    }
    await _submitStandard(amount, l10n);
  }
}
