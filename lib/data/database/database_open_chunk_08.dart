part of 'database_helper.dart';

mixin _DatabaseOpenChunk08 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk08(Database db) async {
    // Check and add company_country_code column (v20)
    try {
      final result = await db.rawQuery(
        "SELECT COUNT(*) as cnt FROM pragma_table_info('app_settings') WHERE name='company_country_code'",
      );
      final hasColumn = (result.first['cnt']! as int) > 0;
      if (!hasColumn) {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN company_country_code TEXT',
        );
      }
    } on Exception catch (e) {
      debugPrint('DB Init Error (company_country_code): $e');
    }
  }
}
