import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wally/models/budget.dart';
import 'package:wally/models/transaction.dart';
import 'package:wally/models/user_profile.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  User? get currentUser => _supabase.auth.currentUser;

  Future<Session?> initialSession() async {
    return _supabase.auth.currentSession;
  }

  // --- Authentification ---

  Future<AuthResponse> signUp(String email, String password) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: 'wally://auth/confirm', // Configuré ici
    );
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<bool> confirmEmail(Uri deepLinkUri) async {
    try {
      final session = await _supabase.auth.getSessionFromUrl(deepLinkUri);
      if (session != null) {
        await _supabase.auth.signOut();
        return true;
      }
      return false;
    } catch (e) {
      throw Exception('Email confirmation failed: ${e.toString()}');
    }
  }

  // --- Gestion du Profil Utilisateur ---
  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      if (response != null) {
        return UserProfile.fromJson(response as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération du profil utilisateur: $e');
      return null;
    }
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    try {
      await _supabase.from('profiles').upsert(profile.toJson());
    } catch (e) {
      print('Erreur lors de la mise à jour du profil utilisateur: $e');
      rethrow;
    }
  }

  // --- Gestion du Budget ---
  Future<Budget?> getBudget(String userId, int month, int year) async {
    try {
      final response = await _supabase
          .from('budgets')
          .select()
          .eq('user_id', userId)
          .eq('month', month)
          .eq('year', year)
          .maybeSingle();

      return response != null ? Budget.fromJson(response) : null;
    } catch (e) {
      print('Erreur lors de la récupération du budget: $e');
      return null;
    }
  }

  Future<void> saveBudget(Budget budget) async {
    await _supabase.from('budgets').upsert(budget.toJson());
  }

  // --- Gestion des Transactions ---
  Future<List<Transaction>> getTransactions(String userId) async {
    try {
      final response = await _supabase
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);

      return (response as List).map((json) => Transaction.fromJson(json)).toList();
    } catch (e) {
      print('Erreur: $e');
      return [];
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      await _supabase.from('transactions').insert(transaction.toJson());
    } catch (e) {
      print('Erreur lors de l\'ajout de la transaction: $e');
      rethrow;
    }
  }

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

}