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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;
        final dotSize = isCompact ? 12.0 : 16.0;
        final margin = isCompact ? 3.0 : 4.0;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            count,
            (index) => Container(
              margin: EdgeInsets.symmetric(horizontal: margin),
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: currentIndex == index
                    ? const Color(0xFF4BC8FB)
                    : Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}
