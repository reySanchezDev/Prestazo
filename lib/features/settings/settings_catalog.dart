part of 'settings_screen.dart';

extension _SettingsCatalog on _SettingsScreenState {
  Widget _buildCatalogCard() {
    return AppCard(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.category,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: AppText(S.of(context).categorizeCustomerAs),
            subtitle: AppText(S.of(context).categorizeCustomerAsDesc),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () {
                    showAppInfoDialog(
                      context,
                      title: S.of(context).catalogInfoTitle,
                      info: S.of(context).catalogInfoDescription,
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () => context.push('/settings/customer-categories'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.calendar_today,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: AppText(S.of(context).paymentFrequencies),
            subtitle: AppText(S.of(context).paymentFrequenciesSubtitle),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () {
                    showAppInfoDialog(
                      context,
                      title: S.of(context).paymentFrequenciesInfoTitle,
                      info: S.of(context).paymentFrequenciesInfoDescription,
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () => context.push('/settings/payment-frequencies'),
          ),
          ListTile(
            leading: const Icon(Icons.assignment_outlined),
            title: AppText(S.of(context).paymentPlans),
            subtitle: AppText(S.of(context).paymentPlansSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/payment-plans'),
          ),
        ],
      ),
    );
  }
}
