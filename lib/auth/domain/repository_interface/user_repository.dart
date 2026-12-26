import 'package:money_tracker_app/auth/domain/entities/user_entity.dart';

abstract class UserRepository {
  Future<UserEntity?> getCurrentUser();
  Future<UserEntity> createLocalUser(String userName, String pin);
  Future<bool> verifyPin(String pin);
  Future<void> updatePin(String newPin);
  Future<void> updateUsername(String userName);
  Future<void> deleteAccount();
}
