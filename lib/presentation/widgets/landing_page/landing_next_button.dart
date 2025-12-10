import 'package:flutter/material.dart';

class LandingNextButton extends StatelessWidget {
  final bool isLastPage;
  final VoidCallback onPressed;
  final String nextLabel;
  final String getStartedLabel;

  const LandingNextButton({
    super.key,
    required this.isLastPage,
    required this.onPressed,
    required this.nextLabel,
    required this.getStartedLabel,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;
        final buttonWidth =
            (availableWidth * 0.8).clamp(220.0, 360.0).toDouble();
        final buttonHeight = availableWidth < 360 ? 52.0 : 60.0;
        final fontSize = availableWidth < 360 ? 20.0 : 24.0;

        return SizedBox(
          width: buttonWidth,
          height: buttonHeight,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4BC8FB),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              textStyle: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: fontSize,
              ),
            ),
            onPressed: onPressed,
            child: Text(isLastPage ? getStartedLabel : nextLabel),
          ),
        );
      },
    );
  }
}
