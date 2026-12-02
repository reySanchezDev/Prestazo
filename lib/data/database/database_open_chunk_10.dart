part of 'database_helper.dart';

mixin _DatabaseOpenChunk10 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk10(Database db) async {
    // Check and add allow_manual_exchange_rate column (v23)
    try {
      final result = await db.rawQuery(
        "SELECT COUNT(*) as cnt FROM pragma_table_info('app_settings') WHERE name='allow_manual_exchange_rate'",
      );
      final hasColumn = (result.first['cnt']! as int) > 0;
      if (!hasColumn) {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN allow_manual_exchange_rate INTEGER NOT NULL DEFAULT 0',
        );
      }
    } on Exception catch (e) {
      debugPrint('DB Init Error (allow_manual_exchange_rate): $e');
    }
  }
}
