import 'package:flutter/material.dart';

class LandingDots extends StatelessWidget {
  final int count;
  final int currentIndex;

  const LandingDots({
    super.key,
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: currentIndex == index
                ? const Color(0xFF4BC8FB)
                : Colors.white,
          ),
        ),
      ),
    );
  }
}
