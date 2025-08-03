import 'package:flutter/material.dart';
import 'package:wally/models/budget.dart';
import 'package:wally/models/transaction.dart';
import 'package:wally/models/user_profile.dart';
import 'package:wally/screens/budget_screen.dart';
import 'package:wally/screens/profile_screen.dart';
import 'package:wally/screens/transactions_screen.dart';
import 'package:wally/services/supabase_service.dart';
import 'package:wally/utils/app_colors.dart';
import 'package:wally/widgets/category_chips.dart';
import 'package:wally/widgets/money_card.dart';
import 'package:wally/widgets/bottom_nav_bar.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _selectedCategoryIndex = 0;
  final SupabaseService _supabaseService = SupabaseService();
  Budget? _currentBudget;
  List<Transaction> _recentTransactions = [];
  UserProfile? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final userId = _supabaseService.currentUser?.id;
      if (userId != null) {
        _userProfile = await _supabaseService.getUserProfile(userId);
        final now = DateTime.now();
        _currentBudget = await _supabaseService.getBudget(userId, now.month, now.year);
        _recentTransactions = await _supabaseService.getTransactions(userId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Transaction> _getFilteredTransactions() {
    switch (_selectedCategoryIndex) {
      case 1: // Dépenses
        return _recentTransactions
            .where((t) => t.type == TransactionType.expense && t.category != TransactionCategory.savings)
            .toList();
      case 2: // Revenus
        return _recentTransactions
            .where((t) => t.type == TransactionType.income)
            .toList();
      case 3: // Épargne
        return _recentTransactions
            .where((t) => t.category == TransactionCategory.savings)
            .toList();
      default: // Tout
        return _recentTransactions;
    }
  }

  double _calculateCategoryUsage(TransactionCategory category) {
    if (_currentBudget == null) return 0.0;
    final totalCategoryAmount = _recentTransactions
        .where((t) => t.type == TransactionType.expense && t.category == category)
        .fold(0.0, (sum, item) => sum + item.amount);

    double allocatedAmount = 0.0;
    if (category == TransactionCategory.needs) {
      allocatedAmount = _currentBudget!.totalBudget * _currentBudget!.needsPercentage;
    } else if (category == TransactionCategory.wants) {
      allocatedAmount = _currentBudget!.totalBudget * _currentBudget!.wantsPercentage;
    }
    return allocatedAmount > 0 ? (totalCategoryAmount / allocatedAmount) * 100 : 0.0;
  }

  double _calculateRemainingBudget() {
    if (_currentBudget == null) return 0.0;
    final totalExpenses = _recentTransactions
        .where((t) => t.type == TransactionType.expense && t.category != TransactionCategory.savings)
        .fold(0.0, (sum, item) => sum + item.amount);
    final totalIncome = _recentTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, item) => sum + item.amount);
    return _currentBudget!.totalBudget - totalExpenses + totalIncome;
  }

  double _calculateCurrentSavings() {
    return _recentTransactions
        .where((t) => t.category == TransactionCategory.savings)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA').format(amount);
  }

  String _getCategoryName(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.needs: return 'Besoins';
      case TransactionCategory.wants: return 'Plaisirs';
      case TransactionCategory.savings: return 'Épargne';
      case TransactionCategory.income: return 'Revenus';
      case TransactionCategory.other: return 'Autres';
      default: return 'Autre';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTransactions = _getFilteredTransactions();

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            // Header avec avatar et recherche...
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonjour,',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textDark.withOpacity(0.7),
                        ),
                      ),
                      Text(
                        _userProfile?.firstName ?? 'Utilisateur 👋',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProfileScreen()),
                    ).then((_) => _fetchData()),
                    child: CircleAvatar(
                      radius: 25,
                      backgroundColor: AppColors.lightBlue,
                      child: Icon(Icons.person, color: AppColors.textLight),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher...',
                    hintStyle: TextStyle(color: AppColors.textDark.withOpacity(0.5)),
                    prefixIcon: Icon(Icons.search, color: AppColors.textDark.withOpacity(0.7)),
                    suffixIcon: Icon(Icons.tune, color: AppColors.textDark.withOpacity(0.7)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Catégories',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                children: [
                  CategoryChip(
                    text: 'Tout',
                    isSelected: _selectedCategoryIndex == 0,
                    onPressed: () => setState(() => _selectedCategoryIndex = 0),
                  ),
                  const SizedBox(width: 10),
                  CategoryChip(
                    text: 'Dépenses',
                    isSelected: _selectedCategoryIndex == 1,
                    onPressed: () => setState(() => _selectedCategoryIndex = 1),
                  ),
                  const SizedBox(width: 10),
                  CategoryChip(
                    text: 'Revenus',
                    isSelected: _selectedCategoryIndex == 2,
                    onPressed: () => setState(() => _selectedCategoryIndex = 2),
                  ),
                  const SizedBox(width: 10),
                  CategoryChip(
                    text: 'Épargne',
                    isSelected: _selectedCategoryIndex == 3,
                    onPressed: () => setState(() => _selectedCategoryIndex = 3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                children: [
                  MoneyCard(
                    title: 'Budget Disponible',
                    description: 'Solde actuel',
                    amount: _formatCurrency(_calculateRemainingBudget()),
                    icon: Icons.account_balance_wallet_rounded,
                    iconColor: AppColors.primaryBlue,
                    cardColor: AppColors.lightBlue.withOpacity(0.2),
                  ),
                  if (_selectedCategoryIndex != 3) ...[
                    MoneyCard(
                      title: 'Besoins (50%)',
                      description: '${_calculateCategoryUsage(TransactionCategory.needs).toStringAsFixed(0)}% utilisé',
                      amount: _formatCurrency((_currentBudget?.totalBudget ?? 0) * (_currentBudget?.needsPercentage ?? 0.5)),
                      icon: Icons.shopping_bag_rounded,
                      iconColor: AppColors.accentOrange,
                      cardColor: AppColors.lightPeach.withOpacity(0.5),
                    ),
                    MoneyCard(
                      title: 'Plaisirs (30%)',
                      description: '${_calculateCategoryUsage(TransactionCategory.wants).toStringAsFixed(0)}% utilisé',
                      amount: _formatCurrency((_currentBudget?.totalBudget ?? 0) * (_currentBudget?.wantsPercentage ?? 0.3)),
                      icon: Icons.celebration_rounded,
                      iconColor: AppColors.primaryBlue,
                      cardColor: AppColors.lightBlue.withOpacity(0.2),
                    ),
                  ],
                  MoneyCard(
                    title: 'Épargne (20%)',
                    description: _selectedCategoryIndex == 3
                        ? 'Total accumulé'
                        : 'Objectif: ${_formatCurrency((_currentBudget?.totalBudget ?? 0) * (_currentBudget?.savingsPercentage ?? 0.2))}',
                    amount: _selectedCategoryIndex == 3
                        ? _formatCurrency(_calculateCurrentSavings())
                        : 'Actuel: ${_formatCurrency(_calculateCurrentSavings())}',
                    icon: Icons.savings_rounded,
                    iconColor: AppColors.accentOrange,
                    cardColor: AppColors.lightPeach.withOpacity(0.5),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _selectedCategoryIndex == 0
                        ? 'Toutes les Transactions'
                        : _selectedCategoryIndex == 1
                        ? 'Dépenses'
                        : _selectedCategoryIndex == 2
                        ? 'Revenus'
                        : 'Épargne',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (filteredTransactions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'Aucune transaction',
                        style: TextStyle(
                          color: AppColors.textDark.withOpacity(0.5),
                        ),
                      ),
                    )
                  else
                    ...filteredTransactions.map((transaction) {
                      return MoneyCard(
                        title: transaction.description,
                        description: '${DateFormat('dd/MM/yyyy').format(transaction.date)} • ${_getCategoryName(transaction.category)}',
                        amount: '${transaction.type == TransactionType.expense ? '-' : '+'}${_formatCurrency(transaction.amount)}',
                        icon: transaction.type == TransactionType.expense
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        iconColor: transaction.type == TransactionType.expense
                            ? Colors.red
                            : Colors.green,
                        cardColor: AppColors.cardBackground,
                      );
                    }).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: (index) {
          setState(() => _selectedIndex = index);
          switch (index) {
            case 1:
              Navigator.push(context, MaterialPageRoute(builder: (context) => const BudgetScreen()))
                  .then((_) => _fetchData());
              break;
            case 2:
              Navigator.push(context, MaterialPageRoute(builder: (context) => const TransactionsScreen()))
                  .then((_) => _fetchData());
              break;
            case 3:
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()))
                  .then((_) => _fetchData());
              break;
          }
        },
      ),
    );
  }
}