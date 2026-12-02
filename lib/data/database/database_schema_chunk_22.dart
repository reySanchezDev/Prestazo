part of 'database_helper.dart';

mixin _DatabaseSchemaChunk22 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk22(Database db) async {
    // AuditLog table
    await db.execute('''
      CREATE TABLE audit_logs (
        audit_log_id TEXT PRIMARY KEY,
        action TEXT NOT NULL,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        details TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }
}
