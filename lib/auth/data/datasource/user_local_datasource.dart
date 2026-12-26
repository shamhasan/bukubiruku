import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:money_tracker_app/auth/domain/entities/user_entity.dart';

class UserLocalDatasource {
  final Database database;

  UserLocalDatasource({required this.database});

  static const String localUserId = 'local_user';

  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    return sha256.convert(bytes).toString();
  }

  Future<UserEntity?> getLocalUser() async {
    final maps = await database.query(
      'local_user',
      where: 'id = ?',
      whereArgs: [localUserId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    final row = maps.first;
    return UserEntity(
      id: row['id'] as String,
      email: '',
      userName: row['username'] as String,
      balance: 0,
      totalIncome: 0,
      totalExpense: 0,
    );
  }

  Future<UserEntity> createLocalUser(String userName, String pin) async {
    final pinHash = _hashPin(pin);
    await database.insert(
      'local_user',
      {
        'id': localUserId,
        'username': userName,
        'pin_hash': pinHash,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return UserEntity(
      id: localUserId,
      email: '',
      userName: userName,
      balance: 0,
      totalIncome: 0,
      totalExpense: 0,
    );
  }

  Future<bool> verifyPin(String pin) async {
    final maps = await database.query(
      'local_user',
      columns: ['pin_hash'],
      where: 'id = ?',
      whereArgs: [localUserId],
      limit: 1,
    );
    if (maps.isEmpty) return false;
    final storedHash = maps.first['pin_hash'] as String;
    return storedHash == _hashPin(pin);
  }

  Future<void> updatePin(String newPin) async {
    final pinHash = _hashPin(newPin);
    await database.update(
      'local_user',
      {'pin_hash': pinHash},
      where: 'id = ?',
      whereArgs: [localUserId],
    );
  }

  Future<void> updateUsername(String userName) async {
    await database.update(
      'local_user',
      {'username': userName},
      where: 'id = ?',
      whereArgs: [localUserId],
    );
  }

  Future<void> deleteLocalUser() async {
    await database.delete('transactions');
    await database.delete(
      'local_user',
      where: 'id = ?',
      whereArgs: [localUserId],
    );
  }
}
