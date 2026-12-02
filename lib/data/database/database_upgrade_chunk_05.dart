part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk05 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk05(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v6 to v7: Add billing_frequency and end_date to loans
    if (oldVersion < 7) {
      await db.execute(
        "ALTER TABLE loans ADD COLUMN billing_frequency TEXT NOT NULL DEFAULT 'MONTHLY'",
      );
      await db.execute('ALTER TABLE loans ADD COLUMN end_date TEXT');
    }
  }
}
