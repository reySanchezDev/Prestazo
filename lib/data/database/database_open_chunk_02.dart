part of 'database_helper.dart';

mixin _DatabaseOpenChunk02 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk02(Database db) async {
    // Check and add backup_path column if missing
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
      }
    } on Exception catch (e) {
      debugPrint('Error checking/adding backup_path: $e');
    }
  }
}
