part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk19 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk19(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration v25: Multi-Currency Refactor (Strict Mode)
    if (oldVersion < 25) {
      await _performV25UpgradeTables(db);
    }
  }
}
