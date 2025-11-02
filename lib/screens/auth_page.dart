// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:mailerx/screens/inbox_page.dart';
import 'package:mailerx/screens/landing_page.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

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
                  onTap: () {
                    //todo signin logic will be added in the future
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InboxPage(
                          username: "Souiki Zakarya Ayyoub",
                          email: "ayoubsouiki@gmail.com",
                        ),
                      ),
                    );
                  },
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
                        Image.asset(
                          "assets/images/google_logo.png",
                          height: 26,
                        ),
                        const SizedBox(width: 12),
                        const Text(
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
