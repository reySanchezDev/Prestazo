part of 'database_helper.dart';

mixin _DatabaseOpenChunk01 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk01(Database db) async {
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
      }
    } on Exception catch (e) {
      debugPrint('Error checking/adding share_receipts_whatsapp: $e');
    }
  }
}
