part of 'settings_screen.dart';

extension _SettingsErrorDialog on _SettingsScreenState {
  void _showErrorDialog(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: AppText(title),
        content: AppText(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: AppText(S.of(context).understood),
          ),
        ],
      ),
    );
  }
}
