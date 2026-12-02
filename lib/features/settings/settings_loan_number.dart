part of 'settings_screen.dart';

extension _SettingsLoanNumber on _SettingsScreenState {
  Future<void> _saveLoanNumber() async {
    final value = _loanNumberController.text.trim();
    if (value.isEmpty) return;

    // Strict validation removed for alphanumeric flexibility.
    // User is trusted to set the correct "Last Used" value.

    // Input is "Last Used", so Next = Input + 1 (using alphanumeric logic)
    final nextNumber = _incrementStringCode(value);
    await _saveSetting('loan_next_number', nextNumber);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: AppText(S.of(context).sequenceUpdated)));
    }
  }
}
