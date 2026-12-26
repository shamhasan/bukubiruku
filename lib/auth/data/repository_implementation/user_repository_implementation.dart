import 'package:money_tracker_app/auth/data/datasource/user_local_datasource.dart';
import 'package:money_tracker_app/auth/domain/entities/user_entity.dart';
import 'package:money_tracker_app/auth/domain/repository_interface/user_repository.dart';

class UserRepositoryImplementation implements UserRepository {
  final UserLocalDatasource localDatasource;

  UserRepositoryImplementation({required this.localDatasource});

  @override
  Future<UserEntity?> getCurrentUser() {
    return localDatasource.getLocalUser();
  }

  @override
  Future<UserEntity> createLocalUser(String userName, String pin) {
    return localDatasource.createLocalUser(userName, pin);
  }

  @override
  Future<bool> verifyPin(String pin) {
    return localDatasource.verifyPin(pin);
  }

  @override
  Future<void> updatePin(String newPin) {
    return localDatasource.updatePin(newPin);
  }

  @override
  Future<void> updateUsername(String userName) {
    return localDatasource.updateUsername(userName);
  }

  @override
  Future<void> deleteAccount() {
    return localDatasource.deleteLocalUser();
  }
}
