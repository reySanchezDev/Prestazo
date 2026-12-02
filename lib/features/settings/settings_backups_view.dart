part of 'settings_screen.dart';

extension _SettingsBackupsView on _SettingsScreenState {
  Future<void> _viewBackups() async {
    final backupService = BackupService.instance;
    final backups = await backupService.getLocalBackups();

    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(
                  S.of(context).localBackups,
                  style: AppTypography.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const Divider(),
            if (backups.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Center(child: AppText(S.of(context).noBackupsAvailable)),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: backups.length,
                  itemBuilder: (_, i) {
                    final backup = backups[i];
                    return ListTile(
                      leading: const Icon(Icons.backup),
                      title: AppText(backup.fileName),
                      subtitle: AppText(
                        '${_formatBackupDate(backup.createdAt)} - ${backup.formattedSize}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.share),
                            onPressed: () async {
                              await backupService.shareBackup(backup.filePath);
                            },
                          ),
                          if (i > 0) // Can't delete most recent
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.danger,
                              ),
                              onPressed: () async {
                                final deleted = await backupService
                                    .deleteBackup(backup.filePath);
                                if (deleted && ctx.mounted) {
                                  Navigator.pop(ctx);
                                  await _viewBackups(); // Refresh
                                }
                              },
                            ),
                        ],
                      ),
                      onTap: () async {
                        // ignore: use_build_context_synchronously // ctx is from builder and used immediately for pop
                        Navigator.pop(ctx);
                        await _confirmRestore(backup.filePath);
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _showExportDialog();
                },
                icon: const Icon(Icons.add),
                label: AppText(S.of(context).createNewBackup),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _pickAndRestoreBackup,
                icon: const Icon(Icons.folder_open),
                label: AppText(S.of(context).searchBackupFile),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
