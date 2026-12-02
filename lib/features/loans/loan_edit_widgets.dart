part of 'loan_edit_screen.dart';

class _FrequencyOption extends StatelessWidget {
  const _FrequencyOption({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.isCompact = false,
  });
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? AppColors.infoDark
        : Theme.of(context).colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(isCompact ? 8 : 16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? primaryColor
                : Theme.of(context).colorScheme.onSurfaceVariant,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? primaryColor.withValues(alpha: 0.1) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? primaryColor
                  : Theme.of(context).colorScheme.onSurfaceVariant,
              size: isCompact ? 24 : 28,
            ),
            SizedBox(height: isCompact ? 4 : 8),
            AppText(
              label,
              style:
                  (isCompact
                          ? AppTypography.bodySmall
                          : AppTypography.titleSmall)
                      .copyWith(
                        color: isSelected ? primaryColor : null,
                        fontWeight: isSelected ? FontWeight.bold : null,
                        fontSize: isCompact ? 10 : null,
                      ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (!isCompact)
              AppText(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
