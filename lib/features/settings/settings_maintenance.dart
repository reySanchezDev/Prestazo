part of 'settings_screen.dart';

extension _SettingsMaintenance on _SettingsScreenState {
  Widget _buildMaintenanceCard() {
    final settingsAsync = ref.watch(appSettingsProvider);
    final backupPath = settingsAsync.value?.backupPath;

    return AppCard(
      child: Column(
        children: [
          // Header for Maintenance
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    S.of(context).maintenanceTitle,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    showAppInfoDialog(
                      context,
                      title: S.of(context).maintenanceTitle,
                      info: S.of(context).maintenanceDescription,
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
            leading: Icon(
              Icons.backup,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.info
                  : AppColors.primary,
            ),
            title: AppText(S.of(context).exportBackup),
            subtitle: AppText(S.of(context).exportBackupDesc),
            onTap: _showExportDialog,
          ),
          if (!kIsWeb &&
              (Platform.isAndroid ||
                  Platform.isWindows ||
                  Platform.isLinux)) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.folder_open, color: AppColors.primary),
              title: AppText(S.of(context).backupFolder),
              subtitle: AppText(
                backupPath ?? S.of(context).backupFolderDefault,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickBackupFolder,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.schedule, color: AppColors.primary),
              title: AppText(S.of(context).scheduledBackupTitle),
              subtitle: AppText(S.of(context).scheduledBackupDesc),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.goNamed('scheduled-backup'),
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.restore, color: AppColors.warning),
            title: AppText(S.of(context).restoreBackup),
            subtitle: AppText(S.of(context).restoreBackupDesc),
            onTap: _restoreBackup,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.sync, color: AppColors.info),
            title: AppText(S.of(context).recalculatePortfolio),
            subtitle: AppText(S.of(context).recalculatePortfolioDesc),
            onTap: _recalculatePortfolio,
          ),

          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: AppColors.danger),
            title: AppText(S.of(context).deleteData),
            subtitle: AppText(S.of(context).deleteDataDesc),
            onTap: _showDeletionOptions,
          ),
        ],
      ),
    );
  }
}
