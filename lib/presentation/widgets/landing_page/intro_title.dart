import 'package:flutter/material.dart';

class IntroTitle extends StatelessWidget {
  const IntroTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final fontSize = (width * 0.15).clamp(40.0, 62.0).toDouble();

    return Text.rich(
      TextSpan(
        children: const [
          TextSpan(text: 'Mailer'),
          TextSpan(
            text: 'X',
            style: TextStyle(color: Color.fromARGB(255, 75, 198, 251)),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}
