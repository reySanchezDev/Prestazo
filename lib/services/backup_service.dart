/// Backup Service
///
/// Centralized service for backup management.
/// Handles:
/// - Creating local SQLite database backups
/// - Managing backup files
/// - Restoring from backup
/// - Sharing backups to external apps
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:prestamos_app/data/database/database_helper.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

part 'backup_file_operations.dart';

/// Debug logging helper - only prints in debug mode
void _log(String message) {
  if (kDebugMode) {
    debugPrint(message);
  }
}

/// Backup file info
/// Información sobre un archivo de respaldo.
class BackupInfo {
  /// Crea una instancia de [BackupInfo].
  const BackupInfo({
    required this.fileName,
    required this.filePath,
    required this.createdAt,
    required this.sizeBytes,
  });

  /// Nombre del archivo del respaldo.
  final String fileName;

  /// Ruta completa al archivo en el sistema de archivos.
  final String filePath;

  /// Fecha y hora en que se creó el respaldo.
  final DateTime createdAt;

  /// Tamaño del archivo en bytes.
  final int sizeBytes;

  /// Tamaño del archivo formateado para humanos (ej: 1.2 MB).
  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  String toString() => 'BackupInfo($fileName, $formattedSize, $createdAt)';
}

/// Service for backup management
/// Servicio encargado de la gestión de respaldos (Backups).
class BackupService with BackupFileOperations {
  // Singleton
  BackupService._();
  static const String _backupFolderName = 'backups';

  /// Instancia única (singleton) de [BackupService].
  static final BackupService instance = BackupService._();

  // Ensure FFI is initialized for Desktop
  void _ensureFfiInitialized() {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  /// Get the backup directory path (Internal)
  @override
  Future<Directory> get _backupDir async {
    final appDir = await getApplicationDocumentsDirectory();
    final backupDir = Directory(path.join(appDir.path, _backupFolderName));
    if (!backupDir.existsSync()) {
      backupDir.createSync(recursive: true);
    }
    return backupDir;
  }

  /// Get the database file path
  /// CRITICAL: Must match exactly what DatabaseHelper uses.
  Future<File> get _databaseFile async {
    final dbPath = await DatabaseHelper().getDatabasePath();
    return File(dbPath);
  }

  /// Restore from a backup file
  Future<bool> restoreFromBackup(String backupPath) async {
    _log('=== RESTORE START ===');
    final dbHelper = DatabaseHelper();

    try {
      final backupFile = File(backupPath);
      if (!backupFile.existsSync()) {
        _log('ERROR: Backup file does not exist: $backupPath');
        return false;
      }

      final backupSize = await backupFile.length();
      _log('Backup file size: $backupSize bytes');

      final dbFile = await _databaseFile;
      final dbPath = dbFile.path;
      _log('Target database path: $dbPath');

      _ensureFfiInitialized();

      // 1. Enable maintenance mode
      _log('Step 1: Setting maintenance mode...');
      dbHelper.maintenanceMode = true;

      // 2. Close Database
      _log('Step 2: Closing database...');
      await dbHelper.close();

      // Add delay
      await Future<void>.delayed(const Duration(milliseconds: 500));

      // 3. Delete database
      _log('Step 3: Deleting current database...');
      await databaseFactory.deleteDatabase(dbPath);

      // 4. Copy backup over
      _log('Step 4: Copying backup file...');
      if (!dbFile.parent.existsSync()) {
        dbFile.parent.createSync(recursive: true);
      }
      backupFile.copySync(dbPath);

      // 5. Verify
      final newDbFile = File(dbPath);
      if (newDbFile.existsSync()) {
        final newSize = newDbFile.lengthSync();
        _log('New database size: $newSize bytes');
      }

      // 6. Force reset database connection
      // This ensures onOpen will run and add missing columns
      _log('Step 6: Force resetting database connection...');
      await dbHelper.forceReset();

      _log('=== RESTORE SUCCESS ===');
      return true;
    } on Exception catch (e, stackTrace) {
      _log('=== RESTORE ERROR ===');
      _log('Error: $e');
      _log('Stack trace: $stackTrace');
      // Force reset to clean up any partial state
      await dbHelper.forceReset();
      return false;
    }
  }

  /// Restore from external file (e.g., from file picker)
  Future<bool> restoreFromExternalFile(String externalPath) async {
    _log('=== EXTERNAL RESTORE START ===');
    try {
      final externalFile = File(externalPath);
      if (!externalFile.existsSync()) {
        _log('ERROR: External file does not exist');
        return false;
      }

      // Copy to temp first
      final tempDir = await getTemporaryDirectory();
      final tempPath = path.join(tempDir.path, 'temp_restore.db');
      final tempFile = File(tempPath);

      // Copy bytes manually
      final bytes = await externalFile.readAsBytes();
      _log('External file size: ${bytes.length} bytes');

      // Basic validation
      if (bytes.length < 16 ||
          String.fromCharCodes(bytes.take(6)) != 'SQLite') {
        _log('ERROR: Not a valid SQLite file');
        return false;
      }

      await tempFile.writeAsBytes(bytes);
      _log('Copied to temp file');

      // Now restore from temp
      final result = await restoreFromBackup(tempPath);

      // Cleanup temp
      if (tempFile.existsSync()) {
        tempFile.deleteSync();
      }

      return result;
    } on Exception catch (e, stackTrace) {
      _log('=== EXTERNAL RESTORE ERROR ===');
      _log('Error: $e');
      _log('Stack trace: $stackTrace');
      return false;
    }
  }

  /// Share a backup file using the system share dialog
  Future<bool> shareBackup(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        return false;
      }

      // Use the actual filename for the share subject
      final fileName = path.basename(filePath);

      final result = await Share.shareXFiles(
        [XFile(filePath, name: fileName)],
        subject: fileName,
        text: 'Respaldo de Prestazo: $fileName',
      );

      return result.status == ShareResultStatus.success;
    } on Exception catch (e) {
      _log('Share error: $e');
      return false;
    }
  }

  /// Share the most recent backup
  Future<bool> shareLatestBackup() async {
    final backups = await getLocalBackups();
    if (backups.isEmpty) {
      final newBackup = await createBackup();
      if (newBackup == null) return false;
      return shareBackup(newBackup.filePath);
    }
    return shareBackup(backups.first.filePath);
  }
}
