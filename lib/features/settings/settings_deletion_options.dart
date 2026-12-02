part of 'settings_screen.dart';

extension _SettingsDeletionOptions on _SettingsScreenState {
  Future<void> _showDeletionOptions() async {
    final option = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: AppText(S.of(context).deleteDialogTitle),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'PAYMENTS'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    S.of(context).deletePayments,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  AppText(
                    S.of(context).deletePaymentsDesc,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'LOANS'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    S.of(context).deleteLoans,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  AppText(
                    S.of(context).deleteLoansDesc,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'CUSTOMERS'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    S.of(context).deleteCustomers,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  AppText(
                    S.of(context).deleteCustomersDesc,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'ALL'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: AppText(
                S.of(context).deleteAll,
                style: const TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (option != null && mounted) {
      // Validate customer deletion constraint
      if (option == 'CUSTOMERS') {
        final dbHelper = ref.read(databaseHelperProvider);
        final hasActive = await dbHelper.hasActiveLoans();

        if (hasActive) {
          if (mounted) {
            _showErrorDialog(
              S.of(context).restrictedAction,
              S.of(context).deleteRestrictedMsg,
            );
          }
          return;
        }
      }

      await _confirmAndExecuteDeletion(option);
    }
  }
}
