part of 'database_helper.dart';

mixin _DatabaseV25Migration on DatabaseHelperBase {
  @override
  Future<void> _performV25Migration(Database db) async {
    debugPrint('Checking V25 Migration status...');

    // Check if payments table needs migration
    final paymentsColumns = await db.rawQuery('PRAGMA table_info(payments)');
    final hasAmountColumn = paymentsColumns.any((c) => c['name'] == 'amount');
    final hasMinorColumn = paymentsColumns.any(
      (c) => c['name'] == 'amount_payment_minor',
    );

    if (!hasAmountColumn && hasMinorColumn) {
      debugPrint('V25: Payments already migrated, skipping');
      return;
    }

    if (!hasAmountColumn) {
      debugPrint(
        'V25: No amount column found, skipping migration (Wait for correct state)',
      );
      // If table is empty or just created, we might not need to do anything,
      // but if it's missing amount and missing minor, it's a broken state.
      // However, if it's a fresh install, _onCreate handles it.
      // If it's a legacy DB without 'amount', something is weird.
      if (!hasMinorColumn) {
        // Force Create if neither exists? No, that's dangerous.
        // But for now, let's assume if 'amount' is missing, it's either new or very old.
        return;
      }
      return;
    }

    // Check if void_reason column exists
    final hasVoidReason = paymentsColumns.any(
      (c) => c['name'] == 'void_reason',
    );

    // CRITICAL FIX: Ensure loans table has currency_code for backfill usage
    try {
      await db.execute(
        "ALTER TABLE loans ADD COLUMN currency_code TEXT DEFAULT 'NIO'",
      );
      debugPrint('V25: Added missing currency_code to loans table');
    } on Exception catch (e) {
      // Column likely already exists, ignore
      debugPrint('V25: currency_code column check/add: $e');
    }

    // 5. Migrate payments table using transaction
    debugPrint('V25: Migrating payments table...');

    final now = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      // Rename old tables
      await txn.execute('ALTER TABLE payments RENAME TO payments_old');
      await txn.execute(
        'ALTER TABLE payment_allocations RENAME TO payment_allocations_old',
      );

      // Create NEW Payments Table
      await txn.execute('''
        CREATE TABLE payments (
          payment_id TEXT PRIMARY KEY,
          loan_id TEXT NOT NULL,
          customer_id TEXT NOT NULL,
          amount_payment_minor INTEGER DEFAULT 0,
          amount_base_minor INTEGER DEFAULT 0,
          amount_loan_minor INTEGER DEFAULT 0,
          payment_currency TEXT DEFAULT 'NIO',
          loan_currency TEXT DEFAULT 'NIO',
          base_currency TEXT DEFAULT 'NIO',
          rate_id TEXT,
          rate_type_used TEXT,
          rate_value_used REAL,
          rate_date_used TEXT,
          reference_rate_value REAL,
          fx_profit_base_minor INTEGER DEFAULT 0,
          fx_status TEXT DEFAULT 'NONE',
          status TEXT DEFAULT 'VALID',
          void_reason_key TEXT,
          voided_at TEXT,
          idempotency_key TEXT DEFAULT '',
          payload_hash TEXT DEFAULT '',
          declared_type TEXT DEFAULT 'MIXED',
          receipt_number INTEGER NOT NULL,
          notes TEXT,
          legacy_migrated_at TEXT,
          legacy_ambiguous INTEGER DEFAULT 0,
          unapplied_minor INTEGER DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL,
          FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE RESTRICT,
          FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT
        )
      ''');

      // Create NEW Allocations Table
      await txn.execute('''
        CREATE TABLE payment_allocations (
          allocation_id TEXT PRIMARY KEY,
          payment_id TEXT NOT NULL,
          amount_loan_minor INTEGER DEFAULT 0,
          allocation_type TEXT DEFAULT 'INTEREST',
          billing_cycle_id TEXT,
          created_at TEXT NOT NULL,
          FOREIGN KEY (payment_id) REFERENCES payments(payment_id) ON DELETE CASCADE,
          FOREIGN KEY (billing_cycle_id) REFERENCES billing_cycles(billing_cycle_id) ON DELETE RESTRICT
        )
      ''');

      // DATA BACKFILL - Payments
      debugPrint('V25: Backfilling Payments...');
      if (hasVoidReason) {
        await txn.execute('''
          INSERT INTO payments (
            payment_id, loan_id, customer_id,
            amount_payment_minor, amount_base_minor, amount_loan_minor,
            payment_currency, loan_currency, base_currency,
            status, void_reason_key, voided_at,
            created_at, updated_at,
            idempotency_key, payload_hash, legacy_migrated_at, legacy_ambiguous,
            receipt_number
          )
          SELECT
            p.payment_id, p.loan_id, l.customer_id,
            CAST(ROUND(COALESCE(p.amount, 0) * 100) AS INTEGER),
            CAST(ROUND(COALESCE(p.amount, 0) * 100) AS INTEGER),
            CAST(ROUND(COALESCE(p.amount, 0) * 100) AS INTEGER),
            COALESCE(l.currency_code, 'NIO'), COALESCE(l.currency_code, 'NIO'), 'NIO',
            COALESCE(p.status, 'VALID'),
            p.void_reason,
            p.voided_at,
            p.created_at, p.created_at,
            'LEGACY_' || p.payment_id, 'LEGACY|' || p.payment_id, '$now', 1,
            0
          FROM payments_old p
          LEFT JOIN loans l ON p.loan_id = l.loan_id
        ''');
      } else {
        await txn.execute('''
          INSERT INTO payments (
            payment_id, loan_id, customer_id,
            amount_payment_minor, amount_base_minor, amount_loan_minor,
            payment_currency, loan_currency, base_currency,
            status,
            created_at, updated_at,
            idempotency_key, payload_hash, legacy_migrated_at, legacy_ambiguous,
            receipt_number
          )
          SELECT
            p.payment_id, p.loan_id, l.customer_id,
            CAST(ROUND(COALESCE(p.amount, 0) * 100) AS INTEGER),
            CAST(ROUND(COALESCE(p.amount, 0) * 100) AS INTEGER),
            CAST(ROUND(COALESCE(p.amount, 0) * 100) AS INTEGER),
            COALESCE(l.currency_code, 'NIO'), COALESCE(l.currency_code, 'NIO'), 'NIO',
            COALESCE(p.status, 'VALID'),
            p.created_at, p.created_at,
            'LEGACY_' || p.payment_id, 'LEGACY|' || p.payment_id, '$now', 1,
            0
          FROM payments_old p
          LEFT JOIN loans l ON p.loan_id = l.loan_id
        ''');
      }

      // DATA BACKFILL - Allocations
      debugPrint('V25: Backfilling Allocations...');
      await txn.execute('''
        INSERT INTO payment_allocations (allocation_id, payment_id, billing_cycle_id, allocation_type, amount_loan_minor, created_at)
        SELECT
          pa.allocation_id, pa.payment_id, pa.billing_cycle_id,
          UPPER(COALESCE(pa.allocation_type, 'INTEREST')),
          CAST(ROUND(COALESCE(pa.amount, 0) * 100) AS INTEGER),
          pa.created_at
        FROM payment_allocations_old pa
      ''');

      // Drop old tables
      await txn.execute('DROP TABLE payments_old');
      await txn.execute('DROP TABLE payment_allocations_old');
    });

    debugPrint('V25 Migration Complete!');
  }

  /// Fix billing cycles with incorrectly calculated interest (100x too high)
  /// Call this method to repair data from the interest calculation bug
}
