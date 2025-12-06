import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'inbox_page.dart';
import 'landing_page.dart';
import '../../services/auth_service.dart';
import '../../l10n/app_localizations.dart';
import '../../logic/cubits/user/user_cubit.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLoading = false;

  Future<void> _handleSignIn() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _isLoading = true);
    try {
      final authService = context.read<AuthService>();
      final success = await authService.signInWithGoogle();

      if (success && mounted) {
        final userCubit = context.read<UserCubit>();
        final name = authService.displayName ?? 'User';
        final email = authService.email ?? 'user@example.com';
        await userCubit.loadOrCreate(name: name, email: email);

        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => const InboxPage()));
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.signInFailed)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A36),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 120,
                    height: 120,
                    child: CircleAvatar(
                      backgroundColor: Color(0xFF4F46E5),
                      child: Icon(
                        Icons.mail_rounded,
                        color: Colors.white,
                        size: 60,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'MailerX',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.appTagline,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 48),
                  _isLoading
                      ? const SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF4F46E5),
                            ),
                          ),
                        )
                      : ElevatedButton.icon(
                          onPressed: _handleSignIn,
                          icon: const Icon(Icons.mail),
                          label: Text(l10n.signinGoogle),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                            backgroundColor: const Color(0xFF4F46E5),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                ],
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const LandingPage(index: 3),
                    ),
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
