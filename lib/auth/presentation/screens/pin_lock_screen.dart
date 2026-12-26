import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:money_tracker_app/auth/presentation/provider/auth_provider.dart';

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({super.key});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final _pinController = TextEditingController();
  bool _canUseBiometric = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometrics() async {
    final available = await context.read<AuthProvider>().canUseBiometrics();
    if (mounted) {
      setState(() => _canUseBiometric = available);
    }
  }

  Future<void> _verifyPin() async {
    final pin = _pinController.text.trim();
    if (pin.length != 6) {
      setState(() => _errorText = 'Masukkan 6 digit PIN');
      return;
    }
    final ok = await context.read<AuthProvider>().unlockWithPin(pin);
    if (!ok && mounted) {
      setState(() => _errorText = 'PIN salah, silakan coba lagi');
      _pinController.clear();
    }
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
    final newPinController = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat PIN Baru'),
        content: TextField(
          controller: newPinController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'PIN Baru (6 digit)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newPin = newPinController.text.trim();
              if (newPin.length == 6) {
                await context.read<AuthProvider>().updatePin(newPin);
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
    final userName = context.watch<AuthProvider>().currentUser?.userName ?? '';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.lock_rounded,
                  size: 64,
                  color: Colors.blueAccent,
                ),
                const SizedBox(height: 16),
                Text(
                  'Halo, $userName',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Masukkan PIN 6 digit untuk melanjutkan',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'PIN',
                    errorText: _errorText,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    if (_errorText != null) setState(() => _errorText = null);
                    if (val.length == 6) _verifyPin();
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _verifyPin,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Buka Aplikasi'),
                ),
                if (_canUseBiometric) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _verifyBiometric(isResetPin: false),
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Gunakan Biometrik'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _verifyBiometric(isResetPin: true),
                    child: const Text('Lupa PIN? Reset dengan Biometrik'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
