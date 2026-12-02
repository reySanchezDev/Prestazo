part of 'settings_screen.dart';

extension _SettingsMonetary on _SettingsScreenState {
  Widget _buildMonetaryCard() {
    return AppCard(
      child: ListTile(
        leading: Icon(
          Icons.monetization_on,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: AppText(S.of(context).monetaryManagement),
        subtitle: AppText(S.of(context).monetarySubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.pushNamed('monetary-settings'),
      ),
    );
  }
}
