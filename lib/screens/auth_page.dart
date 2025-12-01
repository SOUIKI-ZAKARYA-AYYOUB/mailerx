// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mailerx/screens/inbox_page.dart';
import 'package:mailerx/screens/landing_page.dart';
import 'package:mailerx/services/auth_service.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isSigningIn = false;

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

                // Google Sign-In Button
                GestureDetector(
                  onTap: _isSigningIn ? null : _handleGoogleSignIn,
                  child: Container(
                    width: 260,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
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
                        if (_isSigningIn)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else
                          Image.asset(
                            "assets/images/google_logo.png",
                            height: 26,
                          ),
                        const SizedBox(width: 12),
                        Text(
                          _isSigningIn
                              ? "Signing in..."
                              : "Sign in with Google",
                          style: const TextStyle(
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

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isSigningIn = true);

    try {
      final authService = context.read<AuthService>();
      final user = await authService.signInWithGoogle();

      if (!mounted) return;

      if (user != null) {
        // Successfully signed in
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => InboxPage(
              username: user.displayName.isNotEmpty
                  ? user.displayName
                  : user.email,
              email: user.email,
              imgPath: user.photoUrl.isNotEmpty
                  ? user.photoUrl
                  : "assets/images/profile.png",
            ),
          ),
        );
      } else {
        // Sign-in was cancelled or failed
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sign-in cancelled or failed'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isSigningIn = false);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sign-in error: $e'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() => _isSigningIn = false);
    }
  }
}
