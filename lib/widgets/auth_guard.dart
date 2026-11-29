import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Ensures the user is authenticated, pushing [LoginScreen] when needed.
///
/// Returns `true` when the user is (or just became) logged in.
Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) return true;

  final loggedIn = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (context) => const LoginScreen()),
  );
  return loggedIn ?? false;
}

/// Runs an authenticated API [action] with the stored token.
///
/// Asks for a login first when needed. When the server answers `401`
/// (the token was revoked or deleted), the session is cleared, the user is
/// told to log in again and, after a successful login, [action] is retried
/// once. Returns `null` when the user cancels the login. Other
/// [ApiException]s are rethrown for the caller to report.
Future<T?> runAuthenticated<T>(
  BuildContext context,
  Future<T> Function(String token) action,
) async {
  for (var attempt = 0; attempt < 2; attempt++) {
    if (!await ensureLoggedIn(context)) return null;
    if (!context.mounted) return null;

    final authState = context.read<AuthState>();
    try {
      return await action(authState.token!);
    } on ApiException catch (e) {
      if (e.statusCode != 401 || attempt == 1) rethrow;
      await authState.logout();
      if (!context.mounted) return null;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Your session has expired. Please log in again.'),
            backgroundColor: Colors.red,
          ),
        );
    }
  }
  return null;
}
