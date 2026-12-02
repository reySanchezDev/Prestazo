part of 'settings_screen.dart';

extension _SettingsRecalculate on _SettingsScreenState {
  void _recalculatePortfolio() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: AppText(S.of(context).recalculatingPortfolio)),
    );
  }

  // NEW METHODS FOR BACKUP FOLDER & EXPORT
}
