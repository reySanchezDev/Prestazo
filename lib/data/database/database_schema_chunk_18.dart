part of 'database_helper.dart';

mixin _DatabaseSchemaChunk18 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk18(Database db) async {
    // now is already defined above

    await db.execute(
      r"INSERT OR IGNORE INTO currencies VALUES ('NIO', 2, 'C$', 'currency_nio', 1, 'DateTime.now().toIso8601String()', 'DateTime.now().toIso8601String()')",
    );
    await db.execute(
      r"INSERT OR IGNORE INTO currencies VALUES ('USD', 2, '$', 'currency_usd', 1, 'DateTime.now().toIso8601String()', 'DateTime.now().toIso8601String()')",
    );
  }
}
