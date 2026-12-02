part of 'database_helper.dart';

mixin _DatabaseIndexes on DatabaseHelperBase {
  @override
  Future<void> _createIndexes(Database db) async {
    // Customer indexes
    await db.execute(
      'CREATE INDEX idx_customer_frequency_status ON customers(billing_frequency, status)',
    );
    await db.execute('CREATE INDEX idx_customer_name ON customers(full_name)');

    // Loan indexes
    await db.execute(
      'CREATE INDEX idx_loan_customer_status ON loans(customer_id, status)',
    );
    await db.execute('CREATE INDEX idx_loan_status ON loans(status)');

    // BillingCycle indexes
    await db.execute(
      'CREATE UNIQUE INDEX uq_billing_cycle_loan_due ON billing_cycles(loan_id, due_date)',
    );
    await db.execute(
      'CREATE INDEX idx_billing_cycle_loan_status ON billing_cycles(loan_id, status)',
    );
    await db.execute(
      'CREATE INDEX idx_billing_cycle_due_status ON billing_cycles(due_date, status)',
    );

    // Payment indexes (V25: payment_date -> created_at)
    await db.execute(
      'CREATE INDEX idx_payment_loan_date ON payments(loan_id, created_at)',
    );
    await db.execute(
      'CREATE INDEX idx_payment_customer_date ON payments(customer_id, created_at)',
    );
    await db.execute(
      'CREATE UNIQUE INDEX uq_payment_receipt ON payments(receipt_number)',
    );

    // PaymentAllocation indexes
    await db.execute(
      'CREATE INDEX idx_allocation_payment ON payment_allocations(payment_id)',
    );
    await db.execute(
      'CREATE INDEX idx_allocation_cycle ON payment_allocations(billing_cycle_id)',
    );
    // idx_allocation_loan removed as loan_id is no longer in allocations table

    // LoanEvent indexes
    await db.execute(
      'CREATE INDEX idx_loan_event_loan_date ON loan_events(loan_id, created_at)',
    );
    await db.execute(
      'CREATE INDEX idx_loan_event_type ON loan_events(event_type)',
    );

    // AuditLog indexes
    await db.execute(
      'CREATE INDEX idx_audit_action_date ON audit_logs(action, created_at)',
    );
    await db.execute(
      'CREATE INDEX idx_audit_entity ON audit_logs(entity_type, entity_id)',
    );
  }

  /// Insert default settings
  @override
  Future<void> _insertDefaultSettings(Database db) async {
    final settings = AppSettings.defaults();
    await db.insert('app_settings', settings.toMap());
  }

  /// Handle database upgrades
}
