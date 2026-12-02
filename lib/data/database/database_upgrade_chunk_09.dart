part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk09 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk09(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v10 to v11 (Recovery features)
    if (oldVersion < 11) {
      try {
        await db.execute(
          'ALTER TABLE customers ADD COLUMN is_restricted INTEGER DEFAULT 0',
        );
      } on Exception catch (_) {}
      try {
        await db.execute(
          'ALTER TABLE customers ADD COLUMN restriction_reason TEXT',
        );
      } on Exception catch (_) {}
    }
  }
}
