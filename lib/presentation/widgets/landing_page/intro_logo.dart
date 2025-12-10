import 'package:flutter/widgets.dart';

class IntroLogo extends StatelessWidget {
  const IntroLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final logoHeight = (size.height * 0.16).clamp(80.0, 120.0).toDouble();

    return Image.asset(
      'assets/images/mailerx_logo.png',
      height: logoHeight,
    );
  }
}
