part of 'settings_screen.dart';

extension _SettingsPolicies on _SettingsScreenState {
  Widget _buildPoliciesCard() {
    return AppCard(
      child: Column(
        children: [
          ..._settingsPolicyGeneral(),
          ..._settingsPolicyTolerance(),
          ..._settingsPolicyCollectionOrder(),
        ],
      ),
    );
  }
}
