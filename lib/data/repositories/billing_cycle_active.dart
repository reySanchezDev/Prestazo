part of 'billing_cycle_repository.dart';

/// Consulta del ciclo activo de un prÃ©stamo.
mixin BillingCycleActive {
  DatabaseHelper get _databaseHelper;

  /// Obtiene el ciclo activo para un préstamo en una fecha.
  Future<BillingCycle?> getActiveCycle(String loanId, DateTime date) async {
    final db = await _databaseHelper.database;
    final dateStr = date.toIso8601String().split('T')[0];
    final maps = await db.query(
      'billing_cycles',
      where: 'loan_id = ? AND period_start_date <= ? AND period_end_date >= ?',
      whereArgs: [loanId, dateStr, dateStr],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return BillingCycle.fromMap(maps.first);
  }

  /// Obtiene el ciclo pendiente o parcial más próximo.
  Future<BillingCycle?> getCurrentCycle(String loanId) async {
    final db = await _databaseHelper.database;
    final maps = await db.query(
      'billing_cycles',
      where: 'loan_id = ? AND status IN (?, ?)',
      whereArgs: [loanId, AppStatus.cyclePending, AppStatus.cyclePartial],
      orderBy: 'due_date ASC',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return BillingCycle.fromMap(maps.first);
  }

  /// Get active billing cycle for a loan by date (regardless of status)

  /// Elimina todos los ciclos asociados a un préstamo.
  Future<int> deleteBillingCyclesByLoan(String loanId) async {
    final db = await _databaseHelper.database;
    return db.delete(
      'billing_cycles',
      where: 'loan_id = ?',
      whereArgs: [loanId],
    );
  }

  /// Get total pending interest for a loan
}
