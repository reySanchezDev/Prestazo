part of 'database_helper.dart';

mixin _DatabaseV25Tables on DatabaseHelperBase {
  @override
  Future<void> _performV25UpgradeTables(Database db) async {
    debugPrint('Starting V25 Migration...');
    final now = DateTime.now().toIso8601String();

    // 1. Create currencies table (safe - IF NOT EXISTS)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS currencies (
        currency_code TEXT PRIMARY KEY,
        fraction_digits INTEGER NOT NULL DEFAULT 2,
        symbol TEXT,
        name_key TEXT DEFAULT '',
        is_active INTEGER DEFAULT 1,
        created_at TEXT,
        updated_at TEXT
      )
    ''');

    // Insert default currencies
    await db.execute(
      "INSERT OR IGNORE INTO currencies VALUES ('NIO', 2, 'C\$', 'currency_nio', 1, '$now', '$now')",
    );
    await db.execute(
      "INSERT OR IGNORE INTO currencies VALUES ('USD', 2, '\$', 'currency_usd', 1, '$now', '$now')",
    );
    await db.execute(
      "INSERT OR IGNORE INTO currencies VALUES ('EUR', 2, 'â‚¬', 'currency_eur', 1, '$now', '$now')",
    );
    debugPrint('V25: Currencies table ready');

    // 2. Create client_credits_ledger (safe - IF NOT EXISTS)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS client_credits_ledger (
        entry_id TEXT PRIMARY KEY,
        customer_id TEXT NOT NULL,
        reference_payment_id TEXT,
        transaction_type TEXT,
        amount_minor INTEGER,
        created_at TEXT
      )
    ''');
    debugPrint('V25: Credits ledger table ready');

    // 3. Create payment_fx_legs (safe - IF NOT EXISTS)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS payment_fx_legs (
        leg_id TEXT PRIMARY KEY,
        payment_id TEXT NOT NULL,
        step_order INTEGER DEFAULT 1,
        base_currency TEXT DEFAULT 'NIO',
        from_currency TEXT DEFAULT 'NIO',
        to_currency TEXT DEFAULT 'NIO',
        rate_type_used TEXT DEFAULT 'MANUAL',
        rate_value_used REAL DEFAULT 1.0,
        reference_rate_type TEXT,
        reference_rate_value REAL,
        amount_from_minor INTEGER DEFAULT 0,
        amount_to_customer_minor INTEGER DEFAULT 0,
        amount_to_reference_minor INTEGER,
        fx_profit_base_minor INTEGER,
        created_at TEXT
      )
    ''');
    debugPrint('V25: FX Legs table ready');

    // 4. Perform V25 Payments Migration (Extracted Method)
    await _performV25Migration(db);
  }

  /// Helper method to perform V25 migration (backfill payments/allocations)
  /// Can be called from upgrades or schema repair
}
