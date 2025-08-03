import 'package:flutter/material.dart';
import 'package:wally/services/supabase_service.dart';
import 'package:wally/screens/auth/login_screen.dart';

class EmailConfirmationScreen extends StatefulWidget {
  final Uri? deepLinkUri;

  const EmailConfirmationScreen({Key? key, this.deepLinkUri}) : super(key: key);

  @override
  State<EmailConfirmationScreen> createState() => _EmailConfirmationScreenState();
}

class _EmailConfirmationScreenState extends State<EmailConfirmationScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  bool _isLoading = true;
  bool _isSuccess = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _confirmEmail();
  }

  Future<void> _confirmEmail() async {
    if (widget.deepLinkUri == null) {
      setState(() {
        _isLoading = false;
        _error = 'Lien de confirmation invalide';
      });
      return;
    }

    try {
      final success = await _supabaseService.confirmEmail(widget.deepLinkUri!);
      setState(() {
        _isLoading = false;
        _isSuccess = success;
      });

      if (success) {
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : _isSuccess
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, size: 80, color: Colors.green),
            const SizedBox(height: 20),
            const Text(
              'Email confirmé avec succès !',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text('Redirection vers la connexion...'),
          ],
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              _error ?? 'Erreur lors de la confirmation',
              style: const TextStyle(fontSize: 18, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _confirmEmail,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}