part of 'settings_screen.dart';

extension _SettingsFileExists on _SettingsScreenState {
  Future<void> _showFileExistsDialog() async {
    final s = S.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_amber, color: AppColors.warning),
            const SizedBox(width: 8),
            AppText(s.fileExistsTitle),
          ],
        ),
        content: AppText(s.backupFileExistsRename),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: AppText(S.of(context).ok),
          ),
        ],
      ),
    );
  }
}
