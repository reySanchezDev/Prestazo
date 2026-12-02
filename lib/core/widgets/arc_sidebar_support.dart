part of 'arc_sidebar.dart';

extension _ArcSidebarMenu on ArcSideBarState {
  Widget _buildMenuItem(
    ArcSideBarItem item,
    bool isSelected,
    Color accentColor,
    VoidCallback onTap,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? accentColor.withValues(alpha: 0.12)
            : AppColors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: accentColor.withValues(alpha: 0.3))
            : null,
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? accentColor.withValues(alpha: 0.15)
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    item.icon,
                    size: 20,
                    color: isSelected
                        ? accentColor
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? accentColor
                              : colorScheme.onSurface,
                        ),
                      ),
                      if (item.subtitle != null) ...[
                        const SizedBox(height: 2),
                        AppText(
                          item.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 8),
                  Icon(Icons.check_circle, color: accentColor, size: 18),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Elemento de menÃº para la barra lateral Arc.
class ArcSideBarItem {
  /// Crea un elemento para la barra lateral.
  const ArcSideBarItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  /// Icono representativo del elemento.
  final IconData icon;

  /// TÃ­tulo del elemento de menÃº.
  final String title;

  /// SubtÃ­tulo opcional informativo.
  final String? subtitle;

  /// Callback que se ejecuta al presionar este elemento.
  final VoidCallback? onTap;
}

/// Custom clipper for the curved right edge
class _ArcClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width - 30, 0)
      ..quadraticBezierTo(
        size.width,
        size.height * 0.25,
        size.width,
        size.height * 0.5,
      )
      ..quadraticBezierTo(
        size.width,
        size.height * 0.75,
        size.width - 30,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
