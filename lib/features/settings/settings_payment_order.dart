part of 'settings_screen.dart';

extension _SettingsPaymentOrder on _SettingsScreenState {
  void _showPaymentOrderDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: AppText(S.of(context).paymentOrder),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioGroup<String>(
              groupValue: _paymentOrder,
              onChanged: (value) {
                if (value == null) return;
                _updateState(() => _paymentOrder = value);
                _saveSetting('payment_apply_order', value);
                Navigator.pop(ctx);
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: AppText(S.of(context).interestFirst),
                    value: 'INTEREST_FIRST',
                  ),
                  RadioListTile<String>(
                    title: AppText(S.of(context).principalFirst),
                    value: 'PRINCIPAL_FIRST',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
