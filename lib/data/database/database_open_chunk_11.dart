part of 'database_helper.dart';

mixin _DatabaseOpenChunk11 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk11(Database db) async {
    // Check and add payment currency columns (v24)
    final paymentColumns = [
      {'name': 'payment_currency', 'def': 'TEXT'},
      {'name': 'exchange_rate_applied', 'def': 'REAL'},
      {'name': 'exchange_profit', 'def': 'REAL'},
    ];

    for (final col in paymentColumns) {
      try {
        final result = await db.rawQuery(
          "SELECT COUNT(*) as cnt FROM pragma_table_info('payments') WHERE name='${col['name']}'",
        );
        final hasColumn = (result.first['cnt']! as int) > 0;
        if (!hasColumn) {
          await db.execute(
            'ALTER TABLE payments ADD COLUMN ${col['name']} ${col['def']}',
          );
        }
      } on Exception catch (e) {
        debugPrint('DB Init Error (payments columns): $e');
      }
    }
  }
}
