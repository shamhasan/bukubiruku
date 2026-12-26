import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:money_tracker_app/auth/presentation/provider/auth_provider.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';
import 'package:money_tracker_app/core/utils/formatters.dart';
import 'package:money_tracker_app/transaction/domain/entities/transaction.dart';
import 'package:money_tracker_app/transaction/presentation/providers/transaction_provider.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/app_category_icon.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/app_pill_tabs.dart';

class EditTransactionScreen extends StatefulWidget {
  final Transaction transaction;

  const EditTransactionScreen({super.key, required this.transaction});

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _descController;
  late int _typeIndex;
  late String _selectedCategory;

  String get _currentType => _typeIndex == 0 ? 'expense' : 'income';
  List<String> get _categories => _typeIndex == 0
      ? AppCategoryIcon.expenseCategories
      : AppCategoryIcon.incomeCategories;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    _typeIndex = tx.type.toLowerCase() == 'income' ? 1 : 0;
    _amountController = TextEditingController(
      text: AppFormatters.formatNumberOnly(tx.amount),
    );
    _descController = TextEditingController(text: tx.description);
    _selectedCategory = _categories.firstWhere(
      (c) => c.toLowerCase() == tx.category.toLowerCase(),
      orElse: () => _categories.last,
    );
  }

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

  Future<void> _saveChanges() async {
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
    final updated = Transaction(
      id: widget.transaction.id,
      userId: userId,
      description: _descController.text.trim(),
      amount: amount,
      type: _currentType,
      category: _selectedCategory,
      transactionDate: widget.transaction.transactionDate,
    );

    await context.read<TransactionProvider>().updateTransaction(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi berhasil diperbarui')),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isLoading = context.watch<TransactionProvider>().isLoading;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(title: const Text('Edit Transaksi')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                  onPressed: isLoading ? null : _saveChanges,
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Perubahan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
