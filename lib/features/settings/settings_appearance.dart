part of 'settings_screen.dart';

extension _SettingsAppearance on _SettingsScreenState {
  Widget _buildAppearanceCard() {
    final themeMode = ref.watch(themeModeProvider);
    final themeNotifier = ref.read(themeModeProvider.notifier);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Appearance Header
            Row(
              children: [
                Expanded(
                  child: AppText(
                    S.of(context).appearanceTitle,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    showAppInfoDialog(
                      context,
                      title: S.of(context).appearanceTitle,
                      info: S.of(context).appearanceDescription,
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
            const SizedBox(height: 12),
            AppText(S.of(context).themeMode, style: AppTypography.bodyMedium),
            const SizedBox(height: 4),
            AppText(
              S.of(context).themeModeDesc,
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: AppText(S.of(context).light),
                    icon: const Icon(Icons.light_mode),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: AppText(S.of(context).dark),
                    icon: const Icon(Icons.dark_mode),
                  ),
                ],
                selected: {
                  if (themeMode == ThemeMode.system)
                    ThemeMode.light
                  else
                    themeMode,
                },
                onSelectionChanged: (Set<ThemeMode> selected) {
                  themeNotifier.setThemeMode(selected.first);
                },
              ),
            ),
            const Divider(height: 32),
            // Language selector
            Row(
              children: [
                Expanded(
                  child: AppText(
                    S.of(context).language,
                    style: AppTypography.bodyMedium,
                  ),
                ),
                InkWell(
                  onTap: () {
                    showAppInfoDialog(
                      context,
                      title: S.of(context).languageTitle,
                      info: S.of(context).languageDescription,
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
            const SizedBox(height: 4),
            AppText(
              S.of(context).languageDesc,
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _buildLanguageSelector(),
          ],
        ),
      ),
    );
  }
}
