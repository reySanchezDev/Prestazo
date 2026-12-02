part of 'settings_screen.dart';

extension _SettingsValidations on _SettingsScreenState {
  Widget _buildValidationsCard() {
    return AppCard(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.verified_user,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: AppText(S.of(context).dniFormatTitle),
            subtitle: AppText(S.of(context).dniFormatSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/dni-format'),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: AppText(S.of(context).validateUniqueDni),
            subtitle: AppText(
              _validateDni
                  ? S.of(context).validateUniqueDniDesc
                  : S.of(context).validateUniqueDniDescDisabled,
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            value: _validateDni,
            onChanged: (v) {
              _updateState(() => _validateDni = v);
              _saveSetting('validate_dni', v ? 1 : 0);
            },
            secondary: InkWell(
              onTap: () {
                showAppInfoDialog(
                  context,
                  title: S.of(context).validateDniTitle,
                  info: S.of(context).validateDniDescription,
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
          ),
        ],
      ),
    );
  }
}
