part of 'database_helper.dart';

mixin _DatabaseSchemaChunk24 on DatabaseHelperBase {
  @override
  Future<void> _databaseSchemaChunk24(Database db) async {
    // Create indexes
    await _createIndexes(db);
  }
}
