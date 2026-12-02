part of 'database_helper.dart';

mixin _DatabaseOpenChunk05 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk05(Database db) async {
    // Check and add currency_code column to loans table if missing
    try {
      final result = await db.rawQuery(
        "SELECT COUNT(*) as cnt FROM pragma_table_info('loans') WHERE name='currency_code'",
      );
      final hasColumn = (result.first['cnt']! as int) > 0;
      if (!hasColumn) {
        await db.execute(
          "ALTER TABLE loans ADD COLUMN currency_code TEXT DEFAULT 'NIO'",
        );
      }
    } on Exception catch (e) {
      debugPrint('DB Init Error (currency_code in loans): $e');
    }
  }
}
