import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prestamos_app/core/localization/locale_provider.dart';
import 'package:prestamos_app/core/theme/app_colors.dart';
import 'package:prestamos_app/core/theme/app_typography.dart';
import 'package:prestamos_app/core/widgets/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pantalla "Acerca de".
class AboutScreen extends ConsumerWidget {
  /// Crea una instancia de [AboutScreen].
  const AboutScreen({super.key});

  static const _links = [
    _AuthorLink(
      titleKey: 'aboutPortfolioTitle',
      subtitleKey: 'aboutPortfolioSubtitle',
      icon: Icons.work_outline,
      url: 'https://www.reynaldosanchez.dev',
    ),
    _AuthorLink(
      titleKey: 'aboutLinkedInTitle',
      subtitleKey: 'aboutLinkedInSubtitle',
      icon: Icons.badge_outlined,
      url: 'https://www.linkedin.com/in/reynaldo-s%C3%A1nchez-hern%C3%A1ndez/',
    ),
    _AuthorLink(
      titleKey: 'aboutGithubTitle',
      subtitleKey: 'aboutGithubSubtitle',
      icon: Icons.code,
      url: 'https://github.com/reySanchezDev',
    ),
    _AuthorLink(
      titleKey: 'aboutQuantixTitle',
      subtitleKey: 'aboutQuantixSubtitle',
      icon: Icons.language,
      url: 'https://www.quantix.software/es/',
    ),
    _AuthorLink(
      titleKey: 'aboutQuantixBlogTitle',
      subtitleKey: 'aboutQuantixBlogSubtitle',
      icon: Icons.menu_book_outlined,
      url: 'https://blog.quantix.software/',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: AppText(S.of(context).aboutTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // App Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.surfaceElevatedDark
                    : AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(8),
              child: ClipOval(
                child: Image.asset('assets/Icono.png', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 24),
            AppText(
              'Prestazo',
              style: AppTypography.displaySmall.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            AppText(
              '${S.of(context).aboutVersion} 1.0.0',
              style: AppTypography.bodyMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 40),

            // Author information uses Prestazo's existing card and typography.
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    AppText(
                      S.of(context).aboutAuthorName,
                      style: AppTypography.titleLarge.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    AppText(
                      S.of(context).aboutAuthorRole,
                      style: AppTypography.labelMedium.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 1.1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      S.of(context).aboutAuthorProfession,
                      style: AppTypography.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    AppText(
                      S.of(context).aboutAuthorBio,
                      style: AppTypography.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    AppText(
                      S.of(context).aboutCompanyBio,
                      style: AppTypography.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
            AppText(
              S.of(context).aboutConnectTitle,
              style: AppTypography.titleMedium.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                children: [
                  for (final link in _links)
                    _buildContactItem(context: context, link: link),
                ],
              ),
            ),

            const SizedBox(height: 40),
            AppText(
              '${S.of(context).aboutDesignedBy}\n© ${DateTime.now().year} Prestazo',
              textAlign: TextAlign.center,
              style: AppTypography.labelSmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openLink(BuildContext context, String address) async {
    try {
      final opened = await launchUrl(
        Uri.parse(address),
        mode: LaunchMode.externalApplication,
      );
      if (opened || !context.mounted) return;
    } on Exception catch (_) {
      if (!context.mounted) return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: AppText(S.of(context).aboutLinkOpenError)),
    );
  }

  Widget _buildContactItem({
    required BuildContext context,
    required _AuthorLink link,
  }) {
    return ListTile(
      leading: Icon(link.icon, color: Theme.of(context).colorScheme.primary),
      title: AppText(_linkTitle(context, link), style: AppTypography.bodyLarge),
      subtitle: AppText(
        _linkSubtitle(context, link),
        style: AppTypography.bodySmall.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Icon(
        Icons.open_in_new,
        size: 19,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      onTap: () => _openLink(context, link.url),
    );
  }

  String _linkTitle(BuildContext context, _AuthorLink link) {
    return switch (link.titleKey) {
      'aboutPortfolioTitle' => S.of(context).aboutPortfolioTitle,
      'aboutLinkedInTitle' => S.of(context).aboutLinkedInTitle,
      'aboutGithubTitle' => S.of(context).aboutGithubTitle,
      'aboutQuantixTitle' => S.of(context).aboutQuantixTitle,
      _ => S.of(context).aboutQuantixBlogTitle,
    };
  }

  String _linkSubtitle(BuildContext context, _AuthorLink link) {
    return switch (link.subtitleKey) {
      'aboutPortfolioSubtitle' => S.of(context).aboutPortfolioSubtitle,
      'aboutLinkedInSubtitle' => S.of(context).aboutLinkedInSubtitle,
      'aboutGithubSubtitle' => S.of(context).aboutGithubSubtitle,
      'aboutQuantixSubtitle' => S.of(context).aboutQuantixSubtitle,
      _ => S.of(context).aboutQuantixBlogSubtitle,
    };
  }
}

class _AuthorLink {
  const _AuthorLink({
    required this.titleKey,
    required this.subtitleKey,
    required this.icon,
    required this.url,
  });

  final String titleKey;
  final String subtitleKey;
  final IconData icon;
  final String url;
}
