import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:money_tracker_app/auth/domain/entities/user_entity.dart';
import 'package:money_tracker_app/auth/domain/repository_interface/user_repository.dart';

class AuthProvider extends ChangeNotifier {
  final UserRepository repository;
  final LocalAuthentication _localAuth = LocalAuthentication();

  AuthProvider({required this.repository});

  UserEntity? _currentUser;
  UserEntity? get currentUser => _currentUser;

  bool _isUnlocked = false;
  bool get isUnlocked => _isUnlocked;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> checkSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await repository.getCurrentUser();
      _isUnlocked = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setupLocalUser(String userName, String pin) async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await repository.createLocalUser(userName, pin);
      _isUnlocked = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> unlockWithPin(String pin) async {
    final isValid = await repository.verifyPin(pin);
    if (isValid) {
      _isUnlocked = true;
      notifyListeners();
    }
    return isValid;
  }

  Future<bool> canUseBiometrics() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      return canCheck || isSupported;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unlockWithBiometric({
    String reason = 'Verifikasi biometrik untuk membuka BukuBiruKu',
  }) async {
    try {
      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      if (didAuthenticate) {
        _isUnlocked = true;
        notifyListeners();
      }
      return didAuthenticate;
    } catch (_) {
      return false;
    }
  }

  Future<void> updatePin(String newPin) async {
    await repository.updatePin(newPin);
  }

  Future<void> updateUsername(String userName) async {
    await repository.updateUsername(userName);
    _currentUser = await repository.getCurrentUser();
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    await repository.deleteAccount();
    _currentUser = null;
    _isUnlocked = false;
    notifyListeners();
  }

  void lockApp() {
    _isUnlocked = false;
    notifyListeners();
  }
}
