import 'package:supabase_flutter/supabase_flutter.dart';

class AuthHandler {
  static const String redirectUrl = 'wally://auth/confirm';

  static Future<void> configureAuth() async {
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectUrl,
      );
    } catch (e) {
      print('Error configuring OAuth: $e');
    }
  }

  static Future<bool> handleDeepLink(Uri uri) async {
    try {
      if (uri.host == 'auth' && uri.pathSegments.contains('confirm')) {
        final response = await Supabase.instance.client.auth.getSessionFromUrl(uri);

        if (response.session != null) {
          // Correction: Nouvelle méthode pour setSession
          await Supabase.instance.client.auth.setSession(
            response.session!.accessToken,
          );
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error handling deep link: $e');
      return false;
    }
  }

  static Future<void> configureEmailRedirect() async {
    try {
      await Supabase.instance.client.auth.signUp(
        emailRedirectTo: redirectUrl, password: '',
      );
    } catch (e) {
      print('Error configuring email redirect: $e');
    }
  }
}