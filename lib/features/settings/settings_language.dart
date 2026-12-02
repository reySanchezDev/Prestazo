part of 'settings_screen.dart';

extension _SettingsLanguage on _SettingsScreenState {
  Widget _buildLanguageSelector() {
    final currentLocale = ref.watch(localeProvider);
    final localeNotifier = ref.read(localeProvider.notifier);

    // Define options: null = system, es, en
    final options = <Locale?>[null, AppLocales.es, AppLocales.en];
    final l10n = S.of(context);
    final labels = [
      l10n.systemLanguage,
      l10n.spanishLanguage,
      l10n.englishLanguage,
    ];
    final flags = ['Ã°Å¸â€œÂ±', 'Ã°Å¸â€¡ÂªÃ°Å¸â€¡Â¸', 'Ã°Å¸â€¡ÂºÃ°Å¸â€¡Â¸'];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(32),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: List.generate(options.length, (index) {
              final isSelected = currentLocale == options[index];
              return Expanded(
                child: GestureDetector(
                  onTap: () => localeNotifier.setLocale(options[index]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : AppColors.transparent,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText(
                          flags[index],
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: AppText(
                            labels[index],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
