part of 'settings_screen.dart';

extension _SettingsDeletionExecute on _SettingsScreenState {
  Future<void> _confirmAndExecuteDeletion(String option) async {
    final l10n = S.of(context);
    final String title;
    final String message;

    switch (option) {
      case 'PAYMENTS':
        title = S.of(context).deletePaymentsTitle;
        message = S.of(context).deletePaymentsDescription;
      case 'LOANS':
        title = S.of(context).deleteLoansTitle;
        message = S.of(context).deleteLoansDescription;
      case 'CUSTOMERS':
        title = S.of(context).deleteCustomersTitle;
        message = S.of(context).deleteCustomersDescription;
      case 'ALL':
        title =
            '${S.of(context).confirmDeleteTitle} ${S.of(context).deleteAll}';
        message = S.of(context).deleteAllDesc;
      default:
        return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: AppText(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(message),
            const SizedBox(height: 16),
            AppText(
              S.of(context).automaticBackupWarning,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: AppText(S.of(context).cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: AppText(S.of(context).confirmDelete),
          ),
        ],
      ),
    );

    if ((confirmed ?? false) && mounted) {
      try {
        // 1. Create Backup
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(S.of(context).creatingBackup)),
        );

        final backupService = BackupService.instance;
        final backup = await backupService.createBackup();

        if (backup == null) {
          throw Exception(l10n.backupCreationFailedAbort);
        }

        // 2. Execute Deletion
        final dbHelper = ref.read(databaseHelperProvider);

        switch (option) {
          case 'PAYMENTS':
            await dbHelper.deletePaymentsOnly();
          case 'LOANS':
            await dbHelper.deleteLoansAndRelated();
          case 'CUSTOMERS':
            // Logic handled by check above + generic call or specific
            // If we reached here, it's safe to delete customers (no active loans)
            // or simply delete everything related to customers (which implies loans)
            // But the requirement said "cannot... but indicate".
            // If we passed the check, we use deleteCustomersAndRelated which cleans up.
            await dbHelper.deleteCustomersAndRelated();
          case 'ALL':
            await dbHelper.deleteAllData();
        }

        // 3. Global Refresh
        ref.invalidate(appSettingsProvider);
        ref.read(refreshTriggerProvider.notifier).state++;

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(S.of(context).dataDeletedSuccessfully),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } on Exception catch (e) {
        if (mounted) {
          _showErrorDialog(
            S.of(context).error,
            S.of(context).genericError(e.toString()),
          );
        }
      }
    }
  }
}
