import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'inbox_page.dart';
import 'landing_page.dart';
import '../../services/auth_service.dart';
import '../../l10n/app_localizations.dart';
import '../../logic/cubits/user/user_cubit.dart';
import '../widgets/landing_page/google_sign_in_button.dart';
import '../widgets/landing_page/intro_logo.dart';
import '../widgets/landing_page/intro_title.dart';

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
        final email = authService.email;
        if (email == null || email.isEmpty) {
          throw Exception('Missing email from Google sign-in');
        }
        final name = authService.displayName ?? 'User';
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
                  const IntroLogo(),
                  const SizedBox(height: 24),
                  const IntroTitle(),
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
                  GoogleSignInButton(
                    isLoading: _isLoading,
                    onPressed: _handleSignIn,
                    label: l10n.signinGoogle,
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
