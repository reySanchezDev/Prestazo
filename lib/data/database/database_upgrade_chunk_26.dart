part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk26 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk26(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration V31: Add recovery_priority (Recovery Priority Feature)
    if (oldVersion < 31) {
      debugPrint('Running V31 migration: Add recovery_priority');
      try {
        await db.execute(
          "ALTER TABLE app_settings ADD COLUMN recovery_priority TEXT NOT NULL DEFAULT 'CAPITAL_FIRST'",
        );
      } on Exception catch (e) {
        debugPrint('Error adding recovery_priority column: $e');
      }
    }
  }
}
