part of 'database_helper.dart';

mixin _DatabaseOpenChunk07 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk07(Database db) async {
    // Check and add scheduled backup columns (v18)
    final backupColumns = [
      {'name': 'backup_frequency', 'def': "TEXT DEFAULT 'NONE'"},
      {'name': 'backup_retention_days', 'def': 'INTEGER DEFAULT 30'},
      {'name': 'backup_on_loan_creation', 'def': 'INTEGER DEFAULT 0'},
      {'name': 'backup_on_payment', 'def': 'INTEGER DEFAULT 0'},
      {'name': 'backup_schedule_time', 'def': 'TEXT'},
      {'name': 'backup_custom_name', 'def': 'TEXT'},
      {'name': 'backup_retries', 'def': 'INTEGER DEFAULT 3'},
    ];

    for (final col in backupColumns) {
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
        }
      } on Exception catch (e) {
        debugPrint('Error checking/adding ${col['name']}: $e');
      }
    }
  }
}
