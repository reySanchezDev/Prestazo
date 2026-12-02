part of 'settings_screen.dart';

extension _SettingsBackupFolder on _SettingsScreenState {
  Future<void> _pickBackupFolder() async {
    final path = await FilePicker.platform.getDirectoryPath(
      dialogTitle: S.of(context).selectBackupFolder,
      lockParentWindow: true,
    );
    if (path != null) {
      // Save setting directly to DB via repository or helper, but here we use provider?
      // appSettingsProvider is read-only FutureProvider.
      // We need to write via SettingsRepository or Helper.
      // Easiest is to use Helper or Repository directly if available.
      // We have settingsRepositoryProvider.

      try {
        final repo = ref.read(settingsRepositoryProvider);
        await repo.updateSetting('backup_path', path);

        // Refresh provider
        ref.invalidate(appSettingsProvider);
      } on Exception catch (e) {
        if (mounted) _showError(S.of(context).errorSaving('$e'));
      }
    }
  }
}
