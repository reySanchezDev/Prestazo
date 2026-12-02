part of 'settings_screen.dart';

extension _SettingsBackupDate on _SettingsScreenState {
  String _formatBackupDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _confirmRestore(
    String backupPath, {
    bool isExternal = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_amber, color: AppColors.warning),
            const SizedBox(width: 8),
            AppText(S.of(context).restoreBackupTitle),
          ],
        ),
        content: AppText(S.of(context).restoreBackupConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: AppText(S.of(context).cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: AppColors.onWarning,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: AppText(S.of(context).restoreBackup),
          ),
        ],
      ),
    );

    if ((confirmed ?? false) && mounted) {
      try {
        final backupService = BackupService.instance;
        final success = isExternal
            ? await backupService.restoreFromExternalFile(backupPath)
            : await backupService.restoreFromBackup(backupPath);

        if (success && mounted) {
          // Show dialog informing user that app will restart
          await showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: 8),
                  AppText(S.of(context).success),
                ],
              ),
              content: AppText(S.of(context).restoreSuccessRestart),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    // Close the app to force complete restart
                    SystemNavigator.pop();
                  },
                  child: AppText(S.of(context).ok),
                ),
              ],
            ),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(S.of(context).errorRestoringBackup),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      } on Exception catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: AppText(S.of(context).genericError(e.toString())),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    }
  }
}
