part of 'backup_service.dart';

/// File creation, listing, retention, and scheduling operations for backups.
mixin BackupFileOperations {
  Future<Directory> get _backupDir;

  /// Check if a scheduled backup is due.
  Future<void> checkScheduledBackup({
    required String frequency,
    required int retentionDays,
    required int retries,
    String? customName,
  }) async {
    if (frequency == 'NONE') return;

    try {
      final backups = await getLocalBackups();
      if (backups.isEmpty) {
        _log('No backups found, performing initial backup...');
        await createBackup(customName: customName);
        return;
      }

      final latest = backups.first;
      final diff = DateTime.now().difference(latest.createdAt);
      var shouldBackup = false;
      switch (frequency) {
        case 'DAILY':
          shouldBackup = diff.inHours >= 24;
        case 'WEEKLY':
          shouldBackup = diff.inDays >= 7;
        case 'MONTHLY':
          shouldBackup = diff.inDays >= 30;
      }

      if (shouldBackup) {
        _log('Scheduled backup due ($frequency). Last: ${latest.createdAt}');
        await createBackup(customName: customName);
      }
      await _cleanupOldBackups(retentionDays);
    } on Exception catch (e) {
      _log('Error checking scheduled backup: $e');
    }
  }

  /// Trigger a backup manually or by event.
  Future<BackupInfo?> createBackup({
    String? customPath,
    String? customName,
    bool allowOverwrite = false,
  }) async {
    _log('=== BACKUP START (VACUUM INTO) ===');
    try {
      final db = await DatabaseHelper().database;
      final timestamp = DateTime.now();
      String targetPath;

      if (customPath != null) {
        targetPath = customPath;
      } else {
        final backupDir = await _backupDir;
        final name = customName != null && customName.isNotEmpty
            ? '${customName}_${_formatTimestamp(timestamp)}.db'
            : 'backup_${_formatTimestamp(timestamp)}.db';
        targetPath = path.join(backupDir.path, name);
      }

      final targetFile = File(targetPath);
      if (targetFile.existsSync()) {
        if (allowOverwrite || customPath == null) {
          targetFile.deleteSync();
        } else {
          return null;
        }
      }

      final safePath = targetPath.replaceAll("'", "''");
      await db.execute("VACUUM INTO '$safePath'");
      final backupFile = File(targetPath);
      if (!backupFile.existsSync()) return null;

      final stat = backupFile.statSync();
      if (stat.size == 0) return null;
      return BackupInfo(
        fileName: path.basename(targetPath),
        filePath: targetPath,
        createdAt: timestamp,
        sizeBytes: stat.size,
      );
    } on Exception catch (e, stackTrace) {
      _log('=== BACKUP ERROR ===');
      _log('Error: $e');
      _log('Stack trace: $stackTrace');
      return null;
    }
  }

  /// Generate default filename for export: Prestazo_ddMMyy.db.
  String getDefaultExportName() {
    final now = DateTime.now();
    final dateStr =
        '${_pad(now.day)}${_pad(now.month)}${now.year.toString().substring(2)}';
    return 'Prestazo_$dateStr.db';
  }

  /// Get list of all local backups.
  Future<List<BackupInfo>> getLocalBackups() async {
    try {
      final files = await (await _backupDir).list().toList();
      final backups = <BackupInfo>[];
      for (final entity in files) {
        if (entity is! File || !entity.path.endsWith('.db')) continue;
        final stat = entity.statSync();
        final fileName = path.basename(entity.path);
        DateTime createdAt;
        try {
          createdAt = _parseTimestamp(
            fileName.replaceAll('backup_', '').replaceAll('.db', ''),
          );
        } on Exception catch (_) {
          createdAt = stat.modified;
        }
        backups.add(
          BackupInfo(
            fileName: fileName,
            filePath: entity.path,
            createdAt: createdAt,
            sizeBytes: stat.size,
          ),
        );
      }
      backups.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return backups;
    } on Exception catch (_) {
      return [];
    }
  }

  /// Delete a backup file, preserving the most recent backup.
  Future<bool> deleteBackup(String filePath) async {
    try {
      final backups = await getLocalBackups();
      if (backups.length <= 1 || backups.first.filePath == filePath) {
        return false;
      }
      final file = File(filePath);
      if (!file.existsSync()) return false;
      file.deleteSync();
      return true;
    } on Exception catch (_) {
      return false;
    }
  }

  Future<void> _cleanupOldBackups(int retentionDays) async {
    final backups = await getLocalBackups();
    final now = DateTime.now();
    for (final backup in backups) {
      if (now.difference(backup.createdAt).inDays > retentionDays) {
        await deleteBackup(backup.filePath);
      }
    }
  }

  String _formatTimestamp(DateTime dt) =>
      '${dt.year}${_pad(dt.month)}${_pad(dt.day)}_${_pad(dt.hour)}${_pad(dt.minute)}${_pad(dt.second)}';

  DateTime _parseTimestamp(String str) => DateTime(
    int.parse(str.substring(0, 4)),
    int.parse(str.substring(4, 6)),
    int.parse(str.substring(6, 8)),
    int.parse(str.substring(9, 11)),
    int.parse(str.substring(11, 13)),
    int.parse(str.substring(13, 15)),
  );

  String _pad(int n) => n.toString().padLeft(2, '0');
}
