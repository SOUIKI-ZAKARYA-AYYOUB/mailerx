import 'package:flutter/material.dart';
import 'package:mailerx/logic/cubits/landing/landing_cubit.dart';

class LandingPageContent extends StatelessWidget {
  final LandingPageData page;
  final String? localizedTitle;
  final String? localizedDescription;

  const LandingPageContent({
    super.key,
    required this.page,
    this.localizedTitle,
    this.localizedDescription,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(page.image, height: 300),
          const SizedBox(height: 40),
          Text(
            localizedTitle ?? page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            localizedDescription ?? page.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
