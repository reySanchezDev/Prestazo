part of 'settings_screen.dart';

extension _SettingsExport on _SettingsScreenState {
  void _showExportDialog() {
    final backupService = BackupService.instance;
    final defaultName = backupService.getDefaultExportName().replaceAll(
      '.db',
      '',
    );
    final nameController = TextEditingController(text: defaultName);
    final settingsAsync = ref.read(appSettingsProvider);
    final hasCustomFolder = settingsAsync.value?.backupPath != null;
    final backupPath = settingsAsync.value?.backupPath;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: AppText(S.of(context).createBackup),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              S.of(context).backupFileName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                suffixText: '.db',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 16),
            if (hasCustomFolder) ...[
              AppText(
                S.of(context).backupDestFolder,
                style: TextStyle(
                  color: Theme.of(context).hintColor,
                  fontSize: 12,
                ),
              ),
              AppText(
                backupPath!,
                style: const TextStyle(fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
            ],
            AppText(
              S.of(context).backupWhatToDo,
              style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: AppText(S.of(context).cancel),
          ),
          if (hasCustomFolder)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _executeExport(
                  nameController.text.trim(),
                  useCustomFolder: true,
                );
              },
              child: AppText(S.of(context).save),
            ),
          OutlinedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _executeExport(
                nameController.text.trim(),
                useCustomFolder: false,
              );
            },
            child: AppText(
              Platform.isWindows || Platform.isLinux || Platform.isMacOS
                  ? S.of(context).backupSaveAs
                  : S.of(context).share,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _executeExport(
    String baseName, {
    required bool useCustomFolder,
  }) async {
    if (baseName.isEmpty) return;

    Future<void> exportDatabase(
      String baseName, {
      required bool useCustomFolder,
    }) async {
      final fileName = '$baseName.db';

      try {
        // Show loading
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: AppText(S.of(context).backupProcessing)),
          );
        }

        if (!useCustomFolder) {
          // Desktop "Save As" or Mobile "Share"
          if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
            var outputPath = await FilePicker.platform.saveFile(
              dialogTitle: S.of(context).backupSaveDialogTitle,
              fileName: fileName,
              type: FileType.custom,
              allowedExtensions: ['db'],
              lockParentWindow: true,
            );

            if (outputPath == null) {
              return;
            }

            // Ensure .db extension
            if (!outputPath.toLowerCase().endsWith('.db')) {
              outputPath = '$outputPath.db';
            }

            await _performBackup(customPath: outputPath);
            return;
          } else {
            // Mobile Share
            final tempDir = await getTemporaryDirectory();
            final tempPath = path.join(tempDir.path, fileName);
            await _performBackup(customPath: tempPath, isShare: true);
            return;
          }
        }

        // Save to Custom Folder
        final settingsAsync = ref.read(appSettingsProvider);
        final backupPath = settingsAsync.value?.backupPath;

        if (backupPath != null) {
          final targetPath = path.join(backupPath, fileName);

          // Check if folder exists
          final folder = Directory(backupPath);
          if (!folder.existsSync()) {
            if (mounted) _showError(S.of(context).backupFolderNotExist);
            return;
          }

          // Check if file already exists - require name change
          final targetFile = File(targetPath);
          if (targetFile.existsSync()) {
            if (mounted) {
              await _showFileExistsDialog();
              // Reopen export dialog so user can change name
              _showExportDialog();
            }
            return;
          }

          await _performBackup(customPath: targetPath);
        } else {
          if (mounted) _showError(S.of(context).backupNoFolderConfigured);
        }
      } on Exception catch (e) {
        if (mounted) {
          _showError(S.of(context).genericError('$e'));
        }
      }
    }

    await exportDatabase(baseName, useCustomFolder: useCustomFolder);
  }
}
