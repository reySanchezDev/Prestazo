part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk18 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk18(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v19 to v20 (Country of Operation)
    if (oldVersion < 20) {
      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN company_country_code TEXT',
        );
      } on Exception catch (_) {}
    }
  }
}
