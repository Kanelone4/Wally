import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wally/screens/auth/email_confirmation_screen.dart';
import 'package:wally/screens/auth/login_screen.dart';
import 'package:wally/screens/home_screen.dart';
import 'package:wally/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final SupabaseService _supabaseService = SupabaseService();
  late final StreamSubscription<AuthState> _authStateSubscription;
  StreamSubscription<Uri?>? _linkSubscription;
  late AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _initDeepLinks();
    _authStateSubscription = _supabaseService.authStateChanges.listen(_handleAuthChange);
  }

  void _initDeepLinks() async {
    try {
      // Correction ici: utilisation de getInitialLink au lieu de getInitialAppLink
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _handleDeepLink(initialUri);
      }

      _linkSubscription = _appLinks.uriLinkStream.listen(_handleDeepLink);
    } catch (e) {
      debugPrint('Erreur initialisation deep links: $e');
    }
  }

  void _handleDeepLink(Uri? uri) {
    if (uri == null || !mounted) return;
    if (uri.host == 'auth' && uri.pathSegments.contains('confirm')) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => EmailConfirmationScreen(deepLinkUri: uri),
        ),
            (route) => false,
      );
    }
  }

  void _handleAuthChange(AuthState data) {
    if (!mounted) return;
    final event = data.event;
    if (event == AuthChangeEvent.signedIn || event == AuthChangeEvent.signedOut) {
      _redirectUser();
    }
  }

  void _redirectUser() {
    final user = _supabaseService.currentUser;
    final context = this.context;
    if (user != null) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
      );
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _authStateSubscription.cancel();
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Session?>(
      future: _supabaseService.initialSession(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return _supabaseService.currentUser != null
            ? const HomeScreen()
            : const LoginScreen();
      },
    );
  }
}