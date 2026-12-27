import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:money_tracker_app/core/services/version_check_service.dart';
import 'package:money_tracker_app/core/widgets/update_dialog.dart';
import 'package:money_tracker_app/widgets/app_version_footer.dart';
import 'package:provider/provider.dart';
import 'package:money_tracker_app/auth/presentation/provider/auth_provider.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';
import 'package:money_tracker_app/core/theme/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'BB';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<void> _showEditNameDialog(
    BuildContext context,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nama Panggilan'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nama Panggilan'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                await context.read<AuthProvider>().updateUsername(newName);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama berhasil diperbarui')),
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

  Future<void> _showChangePinDialog(BuildContext context) async {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    String? errorText;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Ubah PIN Keamanan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'PIN Lama',
                  errorText: errorText,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'PIN Baru (6 digit)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final auth = context.read<AuthProvider>();
                final ok = await auth.unlockWithPin(oldCtrl.text.trim());
                if (!ok) {
                  setState(() => errorText = 'PIN lama salah');
                  return;
                }
                if (newCtrl.text.trim().length != 6) {
                  setState(() => errorText = 'PIN baru harus 6 digit');
                  return;
                }
                await auth.updatePin(newCtrl.text.trim());
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN berhasil diubah')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteAccountDialog(BuildContext context) async {
    final colors = AppColors.of(context);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Akun & Data?'),
        content: const Text(
          'Semua riwayat transaksi, saldo, dan PIN akan dihapus permanen dari perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await context.read<AuthProvider>().deleteAccount();
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );
  }

  Future<void> _showThemeDialog(BuildContext context) async {
    final themeProvider = context.read<ThemeProvider>();
    final current = themeProvider.themeMode;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilih Tema'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ThemeOption(
              title: 'Ikuti Sistem',
              icon: Icons.brightness_auto_rounded,
              selected: current == ThemeMode.system,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.system);
                Navigator.pop(ctx);
              },
            ),
            _ThemeOption(
              title: 'Terang',
              icon: Icons.light_mode_rounded,
              selected: current == ThemeMode.light,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.light);
                Navigator.pop(ctx);
              },
            ),
            _ThemeOption(
              title: 'Gelap',
              icon: Icons.dark_mode_rounded,
              selected: current == ThemeMode.dark,
              onTap: () {
                themeProvider.setThemeMode(ThemeMode.dark);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkForUpdate(BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mengecek pembaruan...'),
        duration: Duration(seconds: 1),
      ),
    );

    final info = await VersionCheckService().checkForUpdate();
    if (!context.mounted) return;

    if (info == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengecek pembaruan. Periksa koneksi internet.'),
        ),
      );
    } else if (info.hasUpdate) {
      await showUpdateDialog(context, info);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kamu sudah memakai versi terbaru.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final userName =
        context.watch<AuthProvider>().currentUser?.userName ?? 'Pengguna';
    final themeLabel = context.watch<ThemeProvider>().themeLabel;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.gradStart, colors.gradEnd],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  child: Text(
                    _initials(userName),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Akun Lokal · 1 Perangkat',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.edit_outlined, color: colors.primary),
                  title: const Text('Ubah Nama Panggilan'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showEditNameDialog(context, userName),
                ),
                Divider(color: colors.border),
                ListTile(
                  leading: Icon(
                    Icons.lock_outline_rounded,
                    color: colors.primary,
                  ),
                  title: const Text('Ubah PIN Keamanan'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showChangePinDialog(context),
                ),
                Divider(color: colors.border),
                ListTile(
                  leading: Icon(
                    Icons.brightness_6_rounded,
                    color: colors.primary,
                  ),
                  title: const Text('Tema Aplikasi'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        themeLabel,
                        style: TextStyle(fontSize: 12, color: colors.textMuted),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  onTap: () => _showThemeDialog(context),
                ),
                Divider(color: colors.border),
                ListTile(
                  leading: Icon(Icons.storage_rounded, color: colors.success),
                  title: const Text('Status Database'),
                  trailing: Text(
                    'Aktif (SQLite)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.success,
                    ),
                  ),
                ),
                Divider(color: colors.border),
                ListTile(
                  leading: Icon(
                    Icons.system_update_rounded,
                    color: colors.primary,
                  ),
                  title: const Text('Cek Pembaruan'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _checkForUpdate(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.phonelink_lock_rounded,
                    color: colors.primary,
                  ),
                  title: const Text('Kunci Aplikasi Sekarang'),
                  onTap: () {
                    context.read<AuthProvider>().lockApp();
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
                Divider(color: colors.border),
                ListTile(
                  leading: Icon(
                    Icons.delete_forever_rounded,
                    color: colors.error,
                  ),
                  title: Text(
                    'Hapus Akun & Data',
                    style: TextStyle(
                      color: colors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () => _showDeleteAccountDialog(context),
                ),
              ],
            ),
          ),
          const AppVersionFooter(),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return ListTile(
      leading: Icon(icon, color: selected ? colors.primary : colors.textMuted),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          color: selected ? colors.primary : colors.text,
        ),
      ),
      trailing: selected
          ? Icon(Icons.check_rounded, color: colors.primary)
          : null,
      onTap: onTap,
    );
  }
}
