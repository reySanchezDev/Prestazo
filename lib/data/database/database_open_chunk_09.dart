part of 'database_helper.dart';

mixin _DatabaseOpenChunk09 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk09(Database db) async {
    // Check and add rate type columns (v22)
    final rateTypeColumns = [
      {'name': 'disbursement_rate_type', 'def': "TEXT DEFAULT 'SELL'"},
      {'name': 'payment_rate_type', 'def': "TEXT DEFAULT 'BUY'"},
    ];

    for (final col in rateTypeColumns) {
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
