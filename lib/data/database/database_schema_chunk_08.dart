part of 'database_helper.dart';

mixin _DatabaseSchemaChunk08 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk08(Database db) async {
    // Loan table
    await db.execute('''
      CREATE TABLE loans (
        loan_id TEXT PRIMARY KEY,
        customer_id TEXT NOT NULL,
        principal_original REAL NOT NULL,
        principal_balance REAL NOT NULL,
        monthly_interest_rate REAL NOT NULL,
        rate_unit TEXT NOT NULL DEFAULT 'MONTHLY',
        billing_frequency TEXT NOT NULL DEFAULT 'MONTHLY',
        disbursement_date TEXT NOT NULL,
        end_date TEXT,
        status TEXT NOT NULL DEFAULT 'ACTIVE',
        closed_at TEXT,
        notes TEXT,
        loan_number INTEGER,
        currency_code TEXT DEFAULT 'NIO',
        applied_exchange_rate REAL,
        payment_frequency_days INTEGER,
        plan_id TEXT,
        plan_installments_total INTEGER,
        distribute_capital_and_interest INTEGER DEFAULT 0,
        end_date_calculated TEXT,
        loan_day_count_convention TEXT,
        loan_days_per_month INTEGER,
        loan_days_per_year INTEGER,
        loan_proration_rule TEXT,
        loan_rounding_decimals INTEGER,
        loan_rounding_mode TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT
      )
    ''');
  }
}
