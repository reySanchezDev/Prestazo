part of 'database_helper.dart';

mixin _DatabaseSchema on DatabaseHelperBase {
  @override
  Future<void> _onCreate(Database db, int version) async {
    await _databaseSchemaChunk01(db);
    await _databaseSchemaChunk02(db);
    await _databaseSchemaChunk03(db);
    await _databaseSchemaChunk04(db);
    await _databaseSchemaChunk05(db);
    await _databaseSchemaChunk06(db);
    await _databaseSchemaChunk07(db);
    await _databaseSchemaChunk08(db);
    await _databaseSchemaChunk09(db);
    await _databaseSchemaChunk10(db);
    await _databaseSchemaChunk11(db);
    await _databaseSchemaChunk12(db);
    await _databaseSchemaChunk13(db);
    await _databaseSchemaChunk14(db);
    await _databaseSchemaChunk15(db);
    await _databaseSchemaChunk16(db);
    await _databaseSchemaChunk17(db);
    await _databaseSchemaChunk18(db);
    await _databaseSchemaChunk19(db);
    await _databaseSchemaChunk20(db);
    await _databaseSchemaChunk21(db);
    await _databaseSchemaChunk22(db);
    await _databaseSchemaChunk23(db);
    await _databaseSchemaChunk24(db);
    await _databaseSchemaChunk25(db);
  }
}
