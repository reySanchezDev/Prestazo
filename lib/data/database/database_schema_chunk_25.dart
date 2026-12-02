part of 'database_helper.dart';

mixin _DatabaseSchemaChunk25 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk25(Database db) async {
    // Insert default settings
    await _insertDefaultSettings(db);
  }
}
