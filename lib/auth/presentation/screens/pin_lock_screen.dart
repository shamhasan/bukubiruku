import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:money_tracker_app/auth/presentation/provider/auth_provider.dart';
import 'package:money_tracker_app/auth/presentation/widgets/pin_numpad.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({super.key});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  static const int _pinLength = 6;
  String _pin = '';
  bool _canUseBiometric = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final available = await context.read<AuthProvider>().canUseBiometrics();
    if (mounted) setState(() => _canUseBiometric = available);
  }

  Future<void> _onDigitPressed(String digit) async {
    if (_pin.length >= _pinLength) return;
    setState(() {
      _pin += digit;
      _errorText = null;
    });
    if (_pin.length == _pinLength) {
      final ok = await context.read<AuthProvider>().unlockWithPin(_pin);
      if (!ok && mounted) {
        setState(() {
          _errorText = 'PIN salah, silakan coba lagi';
          _pin = '';
        });
      }
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorText = null;
    });
  }

  Future<void> _verifyBiometric({bool isResetPin = false}) async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.unlockWithBiometric(
      reason: isResetPin
          ? 'Verifikasi biometrik untuk mengatur ulang PIN'
          : 'Verifikasi biometrik untuk membuka BukuBiruKu',
    );
    if (ok && isResetPin && mounted) {
      await _showResetPinDialog();
    } else if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Autentikasi biometrik gagal')),
      );
    }
  }

  Future<void> _showResetPinDialog() async {
    final newPinCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat PIN Baru'),
        content: TextField(
          controller: newPinCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'PIN Baru (6 digit)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (newPinCtrl.text.trim().length == 6) {
                await context.read<AuthProvider>().updatePin(
                  newPinCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN berhasil diperbarui')),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final userName = context.watch<AuthProvider>().currentUser?.userName ?? '';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.gradStart, colors.gradEnd],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Halo, $userName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Masukkan 6 digit PIN keamanan',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 28),
                AppPinDots(length: _pinLength, filledCount: _pin.length),
                const SizedBox(height: 14),
                SizedBox(
                  height: 20,
                  child: _errorText != null
                      ? Text(
                          _errorText!,
                          style: TextStyle(
                            color: colors.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      : null,
                ),
                const Spacer(),
                PinNumpad(
                  onDigitPressed: _onDigitPressed,
                  onBackspace: _onBackspace,
                  onBiometricPressed: _canUseBiometric
                      ? () => _verifyBiometric()
                      : null,
                ),
                const SizedBox(height: 12),
                if (_canUseBiometric)
                  TextButton(
                    onPressed: () => _verifyBiometric(isResetPin: true),
                    child: Text(
                      'Lupa PIN? Reset dengan Biometrik',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
