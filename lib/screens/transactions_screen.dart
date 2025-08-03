import 'package:flutter/material.dart';
import 'package:wally/models/transaction.dart';
import 'package:wally/services/supabase_service.dart';
import 'package:wally/utils/app_colors.dart';
import 'package:intl/intl.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({Key? key}) : super(key: key);

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  TransactionType _selectedType = TransactionType.expense;
  TransactionCategory _selectedCategory = TransactionCategory.needs;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  Future<void> _addTransaction() async {
    setState(() => _isLoading = true);
    final userId = _supabaseService.currentUser?.id;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Utilisateur non connecté')),
      );
      setState(() => _isLoading = false);
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Montant invalide')),
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      final transaction = Transaction(
        userId: userId,
        amount: amount,
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        type: _selectedType,
        date: _selectedDate,
      );

      await _supabaseService.addTransaction(transaction);

      _amountController.clear();
      _descriptionController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction ajoutée avec succès!')),
      );

      // Retour à l'écran précédent après ajout
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryBlue,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryBlue,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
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

  List<DropdownMenuItem<TransactionCategory>> _buildCategoryItems() {
    if (_selectedType == TransactionType.income) {
      return [
        DropdownMenuItem(
          value: TransactionCategory.income,
          child: const Text('Revenus'),
        ),
      ];
    } else {
      return [
        DropdownMenuItem(
          value: TransactionCategory.needs,
          child: const Text('Besoins'),
        ),
        DropdownMenuItem(
          value: TransactionCategory.wants,
          child: const Text('Plaisirs'),
        ),
        DropdownMenuItem(
          value: TransactionCategory.savings,
          child: const Text('Épargne'),
        ),
        DropdownMenuItem(
          value: TransactionCategory.other,
          child: const Text('Autres'),
        ),
      ];
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Nouvelle Transaction'),
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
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
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Montant',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: Icon(
                        Icons.attach_money,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _descriptionController,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: Icon(
                        Icons.description,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<TransactionType>(
                          value: _selectedType,
                          onChanged: (type) {
                            setState(() {
                              _selectedType = type!;
                              if (type == TransactionType.income) {
                                _selectedCategory = TransactionCategory.income;
                              } else {
                                _selectedCategory = TransactionCategory.needs;
                              }
                            });
                          },
                          items: [
                            DropdownMenuItem(
                              value: TransactionType.expense,
                              child: const Text('Dépense'),
                            ),
                            DropdownMenuItem(
                              value: TransactionType.income,
                              child: const Text('Revenu'),
                            ),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Type',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<TransactionCategory>(
                          value: _selectedCategory,
                          onChanged: (category) {
                            if (category != null) {
                              setState(() => _selectedCategory = category);
                            }
                          },
                          items: _buildCategoryItems(),
                          decoration: InputDecoration(
                            labelText: 'Catégorie',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: () => _selectDate(context),
                    child: AbsorbPointer(
                      child: TextField(
                        controller: TextEditingController(
                          text: DateFormat('dd/MM/yyyy').format(_selectedDate),
                        ),
                        decoration: InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: Icon(
                            Icons.calendar_today,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _addTransaction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      'Ajouter la Transaction',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}