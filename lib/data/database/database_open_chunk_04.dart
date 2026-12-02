part of 'database_helper.dart';

mixin _DatabaseOpenChunk04 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk04(Database db) async {
    // Check and add capital restriction settings columns (v16)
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
