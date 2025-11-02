import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mailerx/screens/landing_page.dart';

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
      setState(() => _logoOpacity = 1.0);
    });

    //Show the title after 1 second
    Timer(const Duration(seconds: 1), () {
      setState(() => _titleOpacity = 1.0);
    });

    //Navigate to the landing page after 3 seconds total
    Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) =>  LandingPage(index: 0),
          transitionDuration: const Duration(milliseconds: 800),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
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
                child: Image.asset("assets/images/mailerx_logo.png", height: 120),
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