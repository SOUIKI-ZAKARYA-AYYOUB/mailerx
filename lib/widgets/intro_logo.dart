import 'package:flutter/widgets.dart';

class IntroLogo extends StatelessWidget {
  const IntroLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/mailerx_logo.png',
      height: 120,
    );
  }
}
