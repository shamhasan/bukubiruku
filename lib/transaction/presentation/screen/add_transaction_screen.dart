import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:money_tracker_app/auth/presentation/provider/auth_provider.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';
import 'package:money_tracker_app/core/utils/formatters.dart';
import 'package:money_tracker_app/transaction/domain/entities/transaction.dart';
import 'package:money_tracker_app/transaction/presentation/providers/transaction_provider.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/app_category_icon.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/app_pill_tabs.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/scan_ai_banner.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  final _picker = ImagePicker();

  int _typeIndex = 0; // 0 = expense, 1 = income
  String _selectedCategory = AppCategoryIcon.expenseCategories.first;

  String get _currentType => _typeIndex == 0 ? 'expense' : 'income';
  List<String> get _categories => _typeIndex == 0
      ? AppCategoryIcon.expenseCategories
      : AppCategoryIcon.incomeCategories;

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _onTypeChanged(int index) {
    setState(() {
      _typeIndex = index;
      _selectedCategory = _categories.first;
    });
  }

  Future<void> _scanReceipt() async {
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked == null || !mounted) return;

    try {
      final result = await context
          .read<TransactionProvider>()
          .scanReceipt(File(picked.path));
      if (!mounted || result == null) return;

      setState(() {
        _typeIndex = result.type.toLowerCase() == 'income' ? 1 : 0;
        _descController.text = result.description;
        _amountController.text = AppFormatters.formatNumberOnly(result.amount);
        final match = _categories.firstWhere(
          (c) => c.toLowerCase() == result.category.toLowerCase(),
          orElse: () => _categories.last,
        );
        _selectedCategory = match;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memindai struk: $e')),
      );
    }
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    final rawAmount = _amountController.text.replaceAll('.', '').trim();
    final amount = double.tryParse(rawAmount) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal harus lebih dari 0')),
      );
      return;
    }

    final userId = context.read<AuthProvider>().currentUser?.id ?? 'local_user';
    final tx = Transaction(
      id: const Uuid().v4(),
      userId: userId,
      description: _descController.text.trim(),
      amount: amount,
      type: _currentType,
      category: _selectedCategory,
      transactionDate: DateTime.now(),
    );

    final ok = await context.read<TransactionProvider>().addTransaction(tx);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menambahkan transaksi')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final txProvider = context.watch<TransactionProvider>();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ScanAiBanner(
                  isScanning: txProvider.isScanning,
                  onScanPressed: _scanReceipt,
                ),
                const SizedBox(height: 20),
                AppPillTabs(
                  tabs: const ['Pengeluaran', 'Pemasukan'],
                  selectedIndex: _typeIndex,
                  onChanged: _onTypeChanged,
                ),
                const SizedBox(height: 20),
                Text(
                  'Nominal',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    ThousandsSeparatorInputFormatter(),
                  ],
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                  ),
                  decoration: const InputDecoration(
                    prefixText: 'Rp ',
                    hintText: '0',
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Nominal wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Judul / Deskripsi',
                    hintText: 'Mis. Kopi Susu, Gaji Bulanan',
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Deskripsi wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: _categories
                      .map(
                        (cat) => DropdownMenuItem(
                          value: cat,
                          child: Row(
                            children: [
                              Icon(
                                AppCategoryIcon.getIcon(cat, _currentType),
                                size: 18,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(cat),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: txProvider.isLoading ? null : _saveTransaction,
                  child: txProvider.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Transaksi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
