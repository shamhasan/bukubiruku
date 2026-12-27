import 'package:flutter/material.dart';
import 'package:money_tracker_app/core/services/version_check_service.dart';
import 'package:money_tracker_app/core/widgets/update_dialog.dart';
import 'package:provider/provider.dart';
import 'package:money_tracker_app/auth/presentation/provider/auth_provider.dart';
import 'package:money_tracker_app/auth/presentation/screens/profile_screen.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';
import 'package:money_tracker_app/core/utils/formatters.dart';
import 'package:money_tracker_app/core/widgets/floating_center_bottom_nav.dart';
import 'package:money_tracker_app/transaction/presentation/providers/transaction_provider.dart';
import 'package:money_tracker_app/transaction/presentation/screen/add_transaction_screen.dart';
import 'package:money_tracker_app/transaction/presentation/screen/category_summary_screen.dart';
import 'package:money_tracker_app/transaction/presentation/screen/detail_screen.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/app_pill_tabs.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/balance_hero_card.dart';
import 'package:money_tracker_app/transaction/presentation/widgets/transaction_list_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;

  void _openAddTransaction() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _navIndex,
        children: [
          HomeScreenContent(
            onSeeCategory: () => setState(() => _navIndex = 1),
            onOpenAdd: _openAddTransaction,
          ),
          CategorySummaryScreen(
            onBackToHome: () => setState(() => _navIndex = 0),
          ),
        ],
      ),
      bottomNavigationBar: FloatingCenterBottomNav(
        currentIndex: _navIndex,
        onTabChanged: (index) => setState(() => _navIndex = index),
        onAddPressed: _openAddTransaction,
      ),
    );
  }
}

class HomeScreenContent extends StatefulWidget {
  final VoidCallback onSeeCategory;
  final VoidCallback onOpenAdd;

  const HomeScreenContent({
    super.key,
    required this.onSeeCategory,
    required this.onOpenAdd,
  });

  @override
  State<HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<HomeScreenContent> {
  int _filterIndex = 0;
  static const _filterTabs = ['Semua', 'Pengeluaran', 'Pemasukan'];
  static bool _hasCheckedUpdateThisSession = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final authProvider = context.read<AuthProvider>();
      final txProvider = context.read<TransactionProvider>();
      txProvider.setUserId(authProvider.currentUser?.id ?? 'local_user');
      txProvider.fetchTransactions();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUpdateSilently();
    });
  }

  Future<void> _checkUpdateSilently() async {
    if (_hasCheckedUpdateThisSession) return;
    _hasCheckedUpdateThisSession = true;

    final info = await VersionCheckService().checkForUpdate();
    if (!mounted || info == null || !info.hasUpdate) return;

    await showUpdateDialog(context, info);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final auth = context.watch<AuthProvider>();
    final txProvider = context.watch<TransactionProvider>();

    final filtered = txProvider.transactions.where((t) {
      if (_filterIndex == 1) return t.type.toLowerCase() == 'expense';
      if (_filterIndex == 2) return t.type.toLowerCase() == 'income';
      return true;
    }).toList();

    return Container(
      color: colors.background,
      child: RefreshIndicator(
        onRefresh: () => txProvider.fetchTransactions(),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: BalanceHeroCard(
                userName: auth.currentUser?.userName ?? 'Pengguna',
                formattedBalance: AppFormatters.formatRupiah(
                  txProvider.balance,
                ),
                formattedIncome: AppFormatters.formatRupiah(
                  txProvider.totalIncome,
                ),
                formattedExpense: AppFormatters.formatRupiah(
                  txProvider.totalExpense,
                ),
                onProfileTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  );
                },
                onLockTap: () => context.read<AuthProvider>().lockApp(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: widget.onOpenAdd,
                        icon: const Icon(
                          Icons.document_scanner_rounded,
                          size: 18,
                        ),
                        label: const Text('Scan Struk'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.accent,
                          foregroundColor: colors.onAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.onOpenAdd,
                        icon: const Icon(Icons.edit_note_rounded, size: 20),
                        label: const Text('Catat Manual'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: colors.surface,
                          foregroundColor: colors.text,
                          side: BorderSide(color: colors.border),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: AppPillTabs(
                  tabs: _filterTabs,
                  selectedIndex: _filterIndex,
                  onChanged: (index) => setState(() => _filterIndex = index),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Transaksi Terbaru',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onSeeCategory,
                      child: const Text('Lihat Kategori ›'),
                    ),
                  ],
                ),
              ),
            ),
            if (txProvider.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 100),
                    child: Text(
                      'Belum ada transaksi.\nTap + untuk mulai mencatat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.textMuted, fontSize: 14),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                sliver: SliverList.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final tx = filtered[index];
                    return TransactionListItem(
                      transaction: tx,
                      formattedAmount: AppFormatters.formatRupiah(tx.amount),
                      formattedDate: AppFormatters.formatShortDate(
                        tx.transactionDate,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(transaction: tx),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
