part of 'database_helper.dart';

mixin _DatabaseUpgradeChunk08 on DatabaseHelperBase {
  @override
  Future<void> _databaseUpgradeChunk08(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Migration from v9 to v10: Add company settings + Repair DNI/Coords if missing
    if (oldVersion < 10) {
      // Safe add dni/coords if they were missed in a broken v9 state
      try {
        await db.execute('ALTER TABLE customers ADD COLUMN dni TEXT');
      } on Exception catch (_) {}
      try {
        await db.execute('ALTER TABLE customers ADD COLUMN coords TEXT');
      } on Exception catch (_) {}

      try {
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN company_name TEXT',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_company_name INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN company_ruc TEXT',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_company_ruc INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN company_phone TEXT',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_company_phone INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN company_cell TEXT',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_company_cell INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN company_whatsapp TEXT',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_company_whatsapp INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN company_address TEXT',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_company_address INTEGER NOT NULL DEFAULT 0',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN company_logo_path TEXT',
        );
        await db.execute(
          'ALTER TABLE app_settings ADD COLUMN show_company_logo INTEGER NOT NULL DEFAULT 0',
        );
      } on Exception catch (_) {
        // Ignore if columns already exist (though unexpected for v10 columns)
      }
    }
  }
}
