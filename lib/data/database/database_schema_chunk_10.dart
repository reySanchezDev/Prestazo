part of 'database_helper.dart';

mixin _DatabaseSchemaChunk10 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk10(Database db) async {
    // Insert default policy (30/360 standard)
    await db.execute('''
      INSERT INTO business_financial_policies
      (id, day_count_convention, days_per_month, days_per_year, proration_rule,
       rounding_decimals, rounding_mode, is_active, created_at, updated_at)
      VALUES ('default', '30/360', 30, 360, 'CYCLE_PROPORTION', 2, 'HALF_UP', 1, 'DateTime.now().toIso8601String()', 'DateTime.now().toIso8601String()')
    ''');
  }
}
