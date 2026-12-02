part of 'database_helper.dart';

mixin _DatabaseSchemaChunk23 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk23(Database db) async {
    // ExchangeRate table (v21)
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
}
