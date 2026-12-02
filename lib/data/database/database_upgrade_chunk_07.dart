part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk07 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk07(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v8 to v9: Add dni and coords to customers
    if (oldVersion < 9) {
      await db.execute('ALTER TABLE customers ADD COLUMN dni TEXT');
      await db.execute('ALTER TABLE customers ADD COLUMN coords TEXT');
    }
  }
}
