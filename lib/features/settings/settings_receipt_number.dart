part of 'settings_screen.dart';

extension _SettingsReceiptNumber on _SettingsScreenState {
  Future<void> _saveReceiptNumber() async {
    final value = _receiptNumberController.text.trim();
    if (value.isEmpty) return;

    final nextNumber = _incrementStringCode(value);
    await _saveSetting('receipt_next_number', nextNumber);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: AppText(S.of(context).receiptSequenceUpdated)),
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: AppText(msg), backgroundColor: AppColors.danger),
    );
  }
}
