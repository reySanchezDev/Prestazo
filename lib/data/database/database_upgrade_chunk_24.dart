part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk24 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk24(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Run data fix on upgrade
    await fixInterestCalculations(db: db);
  }
}
