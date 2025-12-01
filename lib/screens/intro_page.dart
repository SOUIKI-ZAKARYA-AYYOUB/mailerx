import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mailerx/screens/landing_page.dart';
import 'package:mailerx/screens/inbox_page.dart';
import 'package:mailerx/services/auth_service.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage>
    with SingleTickerProviderStateMixin {
  double _logoOpacity = 0.0;
  double _titleOpacity = 0.0;

  @override
  void initState() {
    super.initState();

    //Show the logo after 300ms
    Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _logoOpacity = 1.0);
    });

    //Show the title after 1 second
    Timer(const Duration(seconds: 1), () {
      if (mounted) setState(() => _titleOpacity = 1.0);
    });

    //Navigate to the landing page or inbox after 3 seconds total
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        _navigateBasedOnAuthState();
      }
    });
  }

  void _navigateBasedOnAuthState() {
    final authService = context.read<AuthService>();

    if (authService.isAuthenticated && authService.currentUser != null) {
      // User is already logged in, go to inbox
      final user = authService.currentUser!;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => InboxPage(
            username: user.displayName.isNotEmpty
                ? user.displayName
                : user.email,
            email: user.email,
            imgPath: user.photoUrl.isNotEmpty
                ? user.photoUrl
                : "assets/images/profile.png",
          ),
          transitionDuration: const Duration(milliseconds: 800),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    } else {
      // User is not logged in, go to landing page
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => LandingPage(index: 0),
          transitionDuration: const Duration(milliseconds: 800),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2A36),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              AnimatedOpacity(
                opacity: _logoOpacity,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeInOut,
                child: Image.asset(
                  "assets/images/mailerx_logo.png",
                  height: 120,
                ),
              ),
              const SizedBox(height: 12),

              // Title
              AnimatedOpacity(
                opacity: _titleOpacity,
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeInOut,
                child: const Text.rich(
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
