part of 'settings_screen.dart';

extension _SettingsBackupExecute on _SettingsScreenState {
  Future<void> _performBackup({
    String? customPath,
    bool isShare = false,
    bool allowOverwrite = false,
  }) async {
    final backupService = BackupService.instance;
    final backup = await backupService.createBackup(
      customPath: customPath,
      allowOverwrite: allowOverwrite,
    );

    if (backup != null && mounted) {
      if (isShare) {
        await backupService.shareBackup(backup.filePath);
      } else {
        // If saved locally (Save As or Custom Folder), show success
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText('${S.of(context).backupSaved} ${backup.fileName}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } else if (mounted) {
      _showError(S.of(context).backupError);
    }
  }

  /// Show dialog when file already exists, requires user to change filename
}
