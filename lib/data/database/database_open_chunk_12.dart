part of 'database_helper.dart';

mixin _DatabaseOpenChunk12 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk12(Database db) async {
    // Auto-create exchange_rates table if missing (v21)
    try {
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='exchange_rates'",
      );
      if (result.isEmpty) {
        debugPrint('Creating missing table: exchange_rates');
        await db.execute('''
          CREATE TABLE exchange_rates (
            rate_id TEXT PRIMARY KEY,
            source_currency TEXT NOT NULL,
            target_currency TEXT NOT NULL,
            rate_date TEXT NOT NULL,
            buy_rate REAL NOT NULL,
            sell_rate REAL NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE UNIQUE INDEX uq_exchange_rate_pair_date ON exchange_rates(source_currency, target_currency, rate_date)',
        );
      }
    } on Exception catch (_) {
      // Ignore exchange_rates table check error
    }
  }
}
