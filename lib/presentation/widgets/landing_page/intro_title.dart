import 'package:flutter/material.dart';

class IntroTitle extends StatelessWidget {
  const IntroTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Mailer'),
          TextSpan(
            text: ' X',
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
    );
  }
}
