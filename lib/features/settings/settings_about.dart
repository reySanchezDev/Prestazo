part of 'settings_screen.dart';

extension _SettingsAbout on _SettingsScreenState {
  Widget _buildAboutCard() {
    return AppCard(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    S.of(context).aboutTitle,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    showAppInfoDialog(
                      context,
                      title: S.of(context).aboutTitle,
                      info: S.of(context).aboutPresentationDescription,
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            title: AppText(S.of(context).appName),
            subtitle: AppText(S.of(context).aboutPresentationSubtitle),
            leading: const Icon(Icons.info_outline),
            onTap: () => context.push('/settings/about'),
          ),
        ],
      ),
    );
  }
}
