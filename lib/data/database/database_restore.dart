part of 'database_helper.dart';

mixin _DatabaseRestore on DatabaseHelperBase {
  Future<void> upgradeRestoredDatabase() async {
    debugPrint('=== UPGRADING RESTORED DATABASE ===');

    // Get database path
    final dbPath = await getDatabasePath();
    debugPrint('Database path: $dbPath');

    // Ensure FFI is initialized for desktop
    if (!kIsWeb &&
        (io.Platform.isWindows || io.Platform.isLinux || io.Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    // Open database directly (not through cached getter)
    Database? db;
    try {
      db = await databaseFactory.openDatabase(dbPath);
      debugPrint('Database opened for upgrade');

      // Check and add share_receipts_whatsapp column if missing
      try {
        final result = await db.rawQuery(
          "SELECT COUNT(*) as cnt FROM pragma_table_info('app_settings') WHERE name='share_receipts_whatsapp'",
        );
        final hasColumn = (result.first['cnt']! as int) > 0;
        if (!hasColumn) {
          debugPrint('Adding missing column: share_receipts_whatsapp');
          await db.execute(
            'ALTER TABLE app_settings ADD COLUMN share_receipts_whatsapp INTEGER DEFAULT 0',
          );
          debugPrint('Column share_receipts_whatsapp added successfully');
        } else {
          debugPrint('Column share_receipts_whatsapp already exists');
        }
      } on Exception catch (e) {
        debugPrint('Error checking/adding share_receipts_whatsapp: $e');
      }

      // Check and add backup_path column if missing (v13)
      try {
        final result = await db.rawQuery(
          "SELECT COUNT(*) as cnt FROM pragma_table_info('app_settings') WHERE name='backup_path'",
        );
        final hasColumn = (result.first['cnt']! as int) > 0;
        if (!hasColumn) {
          debugPrint('Adding missing column: backup_path');
          await db.execute(
            'ALTER TABLE app_settings ADD COLUMN backup_path TEXT',
          );
          debugPrint('Column backup_path added successfully');
        } else {
          debugPrint('Column backup_path already exists');
        }
      } on Exception catch (e) {
        debugPrint('Error checking/adding backup_path: $e');
      }

      // Check and add capital restriction columns (v16)
      final v16Columns = [
        {'name': 'enable_capital_restriction', 'def': 'INTEGER DEFAULT 1'},
        {'name': 'capital_restriction_days', 'def': 'INTEGER DEFAULT 10'},
      ];

      for (final col in v16Columns) {
        try {
          final result = await db.rawQuery(
            "SELECT COUNT(*) as cnt FROM pragma_table_info('app_settings') WHERE name='${col['name']}'",
          );
          final hasColumn = (result.first['cnt']! as int) > 0;
          if (!hasColumn) {
            debugPrint('Adding missing column: ${col['name']}');
            await db.execute(
              'ALTER TABLE app_settings ADD COLUMN ${col['name']} ${col['def']}',
            );
            debugPrint('Column ${col['name']} added successfully');
          } else {
            debugPrint('Column ${col['name']} already exists');
          }
        } on Exception catch (e) {
          debugPrint('Error checking/adding ${col['name']}: $e');
        }
      }

      debugPrint('=== UPGRADE COMPLETE ===');
    } finally {
      // Close the direct connection
      if (db != null && db.isOpen) {
        await db.close();
        debugPrint('Database closed after upgrade');
      }
    }
  }

  /// Close database
  /// Close database
}
