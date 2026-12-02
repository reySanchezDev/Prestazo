part of 'database_helper.dart';

mixin _DatabaseOpen on DatabaseHelperBase {
  @override
  Future<void> _onOpen(Database db) async {
    await _databaseOpenChunk01(db);
    await _databaseOpenChunk02(db);
    await _databaseOpenChunk03(db);
    await _databaseOpenChunk04(db);
    await _databaseOpenChunk05(db);
    await _databaseOpenChunk06(db);
    await _databaseOpenChunk07(db);
    await _databaseOpenChunk08(db);
    await _databaseOpenChunk09(db);
    await _databaseOpenChunk10(db);
    await _databaseOpenChunk11(db);
    await _databaseOpenChunk12(db);
    await _databaseOpenChunk13(db);
    await _databaseOpenChunk14(db);
    await _databaseOpenChunk15(db);
    await _databaseOpenChunk16(db);
    await _databaseOpenChunk17(db);
    await _databaseOpenChunk18(db);
    await _databaseOpenChunk19(db);
    await _databaseOpenChunk20(db);
  }
}
