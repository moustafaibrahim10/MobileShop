import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/components/app_empty_view.dart';
import '../../../../shared/components/app_error_view.dart';
import '../../../../shared/components/app_loading.dart';
import '../../domain/entities/shop_transaction.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';
import '../widgets/drawer_income_dialog.dart';
import '../widgets/recharge_asset_dialog.dart';
import '../widgets/transaction_card.dart';
import 'transaction_details_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionsCubit>().loadTransactions();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.transactionHistory),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_downward_rounded, color: AppColors.success),
            tooltip: isArabic ? 'إيداع بالدرج' : 'Drawer Income',
            onPressed: () => DrawerIncomeDialog.show(context),
          ),
          IconButton(
            icon: const Icon(Icons.bolt_rounded, color: AppColors.iosSystemBlue),
            tooltip: isArabic ? 'شحن مكنة/محفظة' : 'Recharge Asset',
            onPressed: () => RechargeAssetDialog.show(context),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0),
        child: FloatingActionButton.extended(
          heroTag: 'transactions_fab',
          onPressed: () => Navigator.pushNamed(context, Routes.addTransaction),
          backgroundColor: AppColors.secondary,
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text(l10n.newEntry, style: const TextStyle(color: Colors.white)),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: isArabic ? 'بحث برقم هاتف العميل أو الاسم...' : 'Search customer phone or name...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                filled: true,
                fillColor: AppColors.surfaceVariant.withValues(alpha: 0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<TransactionsCubit>().loadTransactions(),
              child: BlocBuilder<TransactionsCubit, TransactionsState>(
                builder: (context, state) {
                  if (state is TransactionsInitial || state is TransactionsLoading) {
                    return AppLoading(message: l10n.loadingTransactionHistory);
                  } else if (state is TransactionsError) {
                    return AppErrorView(
                      message: state.message,
                      onRetry: () => context.read<TransactionsCubit>().loadTransactions(),
                    );
                  } else if (state is TransactionsEmpty) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.6,
                        child: AppEmptyView(
                          title: l10n.noTransactionsTitle,
                          message: l10n.noTransactionsMsg,
                        ),
                      ),
                    );
                  } else if (state is TransactionsLoaded) {
                    List<ShopTransaction> filtered = state.transactions;
                    if (_searchQuery.isNotEmpty) {
                      filtered = state.transactions.where((tx) {
                        final phone = tx.customerPhoneNumber?.toLowerCase() ?? '';
                        final name = tx.customerName?.toLowerCase() ?? '';
                        final ref = tx.referenceTransactionNumber?.toLowerCase() ?? '';
                        return phone.contains(_searchQuery) ||
                            name.contains(_searchQuery) ||
                            ref.contains(_searchQuery);
                      }).toList();
                    }

                    if (filtered.isEmpty) {
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppEmptyView(
                                title: isArabic
                                    ? 'لا توجد نتائج بحث'
                                    : 'No results found',
                                message: isArabic
                                    ? 'جرب البحث برقم تليفون آخر أو إعادة ضبط البحث'
                                    : 'Try searching for another phone number or name',
                              ),
                              if (state.hasMore ||
                                  state.isLoadingMore ||
                                  state.loadMoreError != null)
                                _buildLoadMoreFooter(context, state, isArabic),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 160),
                      itemCount: filtered.length +
                          1 +
                          (state.hasMore ||
                                  state.isLoadingMore ||
                                  state.loadMoreError != null
                              ? 1
                              : 0),
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          final loadedCount = state.hasMore
                              ? '${state.transactions.length}+'
                              : '${state.transactions.length}';
                          final count = _searchQuery.isEmpty
                              ? loadedCount
                              : '${filtered.length} / $loadedCount';
                          return SizedBox(
                            height: 28,
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                '${l10n.transactionsCount}: $count',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                              ),
                            ),
                          );
                        }

                        if (index > filtered.length) {
                          return _buildLoadMoreFooter(context, state, isArabic);
                        }

                        final tx = filtered[index - 1];
                        return TransactionCard(
                          transaction: tx,
                          onTap: () async {
                            try {
                              final details = await context.read<TransactionsCubit>().loadTransactionDetails(tx.id);
                              if (!context.mounted) return;
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TransactionDetailsScreen(transaction: details),
                                ),
                              );
                            } catch (_) {
                              if (!context.mounted) return;
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TransactionDetailsScreen(transaction: tx),
                                ),
                              );
                            }
                          },
                        );
                      },
                    );
                  }
                  return AppLoading(message: l10n.loadingTransactionHistory);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreFooter(
    BuildContext context,
    TransactionsLoaded state,
    bool isArabic,
  ) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.loadMoreError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.loadMoreError!),
            TextButton(
              onPressed: () =>
                  context.read<TransactionsCubit>().loadMoreTransactions(),
              child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
            ),
          ],
        ),
      );
    }

    return Center(
      child: TextButton.icon(
        onPressed: () =>
            context.read<TransactionsCubit>().loadMoreTransactions(),
        icon: const Icon(Icons.expand_more_rounded),
        label: Text(isArabic ? 'تحميل 50 معاملة أخرى' : 'Load 50 more'),
      ),
    );
  }
}
