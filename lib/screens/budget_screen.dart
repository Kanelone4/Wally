import 'package:flutter/material.dart';
import 'package:wally/models/budget.dart';
import 'package:wally/services/supabase_service.dart';
import 'package:wally/utils/app_colors.dart';
import 'package:intl/intl.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({Key? key}) : super(key: key);

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _totalBudgetController = TextEditingController();
  Budget? _currentBudget;
  bool _isLoading = true;
  double _needsPercentage = 0.5;
  double _wantsPercentage = 0.3;
  double _savingsPercentage = 0.2;

  @override
  void initState() {
    super.initState();
    _fetchBudget();
  }

  Future<void> _fetchBudget() async {
    setState(() => _isLoading = true);
    try {
      final userId = _supabaseService.currentUser?.id;
      if (userId != null) {
        final now = DateTime.now();
        _currentBudget = await _supabaseService.getBudget(userId, now.month, now.year);
        if (_currentBudget != null) {
          _totalBudgetController.text = _currentBudget!.totalBudget.toStringAsFixed(2);
          _needsPercentage = _currentBudget!.needsPercentage;
          _wantsPercentage = _currentBudget!.wantsPercentage;
          _savingsPercentage = _currentBudget!.savingsPercentage;
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveBudget() async {
    setState(() => _isLoading = true);
    final userId = _supabaseService.currentUser?.id;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Utilisateur non connecté')),
      );
      setState(() => _isLoading = false);
      return;
    }

    final totalBudget = double.tryParse(_totalBudgetController.text);
    if (totalBudget == null || totalBudget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Budget total invalide')),
      );
      setState(() => _isLoading = false);
      return;
    }

    final now = DateTime.now();
    final budgetToSave = Budget(
      id: _currentBudget?.id,
      userId: userId,
      month: now.month,
      year: now.year,
      totalBudget: totalBudget,
      needsPercentage: _needsPercentage,
      wantsPercentage: _wantsPercentage,
      savingsPercentage: _savingsPercentage,
    );

    try {
      await _supabaseService.saveBudget(budgetToSave);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Budget enregistré!')),
      );
      await _fetchBudget();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA').format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Mon Budget'),
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        Text(
        'Budget pour ${DateFormat.yMMMM('fr_FR').format(DateTime.now())}',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryBlue,
        ),
      ),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
        BoxShadow(
        color: Colors.grey.withOpacity(0.1),
        spreadRadius: 1,
        blurRadius: 5,
        offset: const Offset(0, 3),
        )],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Budget Total Mensuel',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _totalBudgetController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Ex: 200000',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
              prefixIcon: Icon(
                  Icons.attach_money,
                  color: AppColors.accentOrange),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Répartition (50/30/20)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          _buildCategorySlider(
              'Besoins (${(_needsPercentage * 100).toStringAsFixed(0)}%)',
              _needsPercentage,
              AppColors.primaryBlue),
          _buildCategorySlider(
              'Plaisirs (${(_wantsPercentage * 100).toStringAsFixed(0)}%)',
              _wantsPercentage,
              AppColors.accentOrange),
          _buildCategorySlider(
              'Épargne (${(_savingsPercentage * 100).toStringAsFixed(0)}%)',
              _savingsPercentage,
              AppColors.lightBlue),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saveBudget,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              padding: const EdgeInsets.symmetric(
                  horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text(
              'Enregistrer',
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.white),
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 20),
    if (_currentBudget != null) _buildBudgetSummaryCard(),
    ],
    ),
    ),
    );
  }

  Widget _buildCategorySlider(String title, double percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: AppColors.textDark.withOpacity(0.8)),
          ),
          Slider(
            value: percentage,
            min: 0.0,
            max: 1.0,
            divisions: 20,
            activeColor: color,
            inactiveColor: color.withOpacity(0.3),
            onChanged: (newValue) {
              setState(() {
                if (title.contains('Besoins')) {
                  _needsPercentage = newValue;
                  // Ajuster les autres pour garder la somme à 100%
                  final remaining = 1.0 - newValue;
                  _wantsPercentage = remaining * 0.6; // 60% du reste
                  _savingsPercentage = remaining * 0.4; // 40% du reste
                } else if (title.contains('Plaisirs')) {
                  _wantsPercentage = newValue;
                  final remaining = 1.0 - _needsPercentage - newValue;
                  _savingsPercentage = remaining;
                } else {
                  _savingsPercentage = newValue;
                  final remaining = 1.0 - _needsPercentage - newValue;
                  _wantsPercentage = remaining;
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetSummaryCard() {
    final totalBudget = _currentBudget!.totalBudget;
    final needsAmount = totalBudget * _currentBudget!.needsPercentage;
    final wantsAmount = totalBudget * _currentBudget!.wantsPercentage;
    final savingsAmount = totalBudget * _currentBudget!.savingsPercentage;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.1),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Résumé du Budget',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 15),
          _buildSummaryRow('Budget Total', _formatCurrency(totalBudget),
              AppColors.primaryBlue),
          _buildSummaryRow('Alloué aux Besoins', _formatCurrency(needsAmount),
              AppColors.accentOrange),
          _buildSummaryRow('Alloué aux Plaisirs', _formatCurrency(wantsAmount),
              AppColors.lightBlue),
          _buildSummaryRow('Alloué à l\'Épargne', _formatCurrency(savingsAmount),
              AppColors.primaryBlue),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
                fontSize: 16,
                color: AppColors.textDark.withOpacity(0.8)),
          ),
          Text(
            value,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color),
          ),
        ],
      ),
    );
  }
}