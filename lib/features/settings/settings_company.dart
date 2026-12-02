part of 'settings_screen.dart';

extension _SettingsCompany on _SettingsScreenState {
  Widget _buildCompanyCard() {
    return AppCard(
      child: ListTile(
        leading: Icon(
          Icons.business,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: AppText(S.of(context).companyData),
        subtitle: AppText(S.of(context).companySubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/settings/company'),
      ),
    );
  }
}
