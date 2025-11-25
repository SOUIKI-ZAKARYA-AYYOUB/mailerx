import 'package:flutter/material.dart';
import 'package:mailerx/email_provider.dart';
import 'package:mailerx/screens/inbox_page.dart';
import 'package:mailerx/screens/landing_page.dart';
import 'package:mailerx/services/auth_service.dart';
import 'package:provider/provider.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isSigningIn = false;
  String? _errorMessage;

  Future<void> _handleGoogleSignIn(BuildContext context) async {
    final authService = context.read<AuthService>();
    final emailProvider = context.read<EmailProvider>();

    setState(() {
      _isSigningIn = true;
      _errorMessage = null;
    });

    try {
      final user = await authService.signInWithGoogle();
      if (user == null) {
        throw Exception('Google sign-in cancelled');
      }

      await emailProvider.fetchEmails(authService);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => InboxPage(
            username: user.displayName,
            email: user.email,
            imgPath: user.photoUrl.isEmpty ? "assets/images/profile.png" : user.photoUrl,
          ),
        ),
      );
    } catch (e) {
      setState(() => _errorMessage = 'Sign-in failed: $e');
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A36),
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/images/mailerx_logo.png", height: 120),
                const SizedBox(height: 12),
                const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: "Mailer"),
                      TextSpan(
                        text: "X",
                        style: TextStyle(
                          color: Color.fromARGB(255, 75, 198, 251),
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 62,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 60),
                if (_errorMessage != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                GestureDetector(
                  onTap: _isSigningIn ? null : () => _handleGoogleSignIn(context),
                  child: Container(
                    width: 260,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _isSigningIn ? Colors.white70 : Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          offset: const Offset(0, 3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          "assets/images/google_logo.png",
                          height: 26,
                        ),
                        const SizedBox(width: 12),
                        _isSigningIn
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text(
                                "Sign in with Google",
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 40,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => LandingPage(index: 3),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
