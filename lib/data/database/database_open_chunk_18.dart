part of 'database_helper.dart';

mixin _DatabaseOpenChunk18 on DatabaseHelperBase {
  @override
  Future<void> _databaseOpenChunk18(Database db) async {
    // Fix payment_plans min_amount/max_amount NULL constraint (was NOT NULL, should allow NULL)
  }
}
