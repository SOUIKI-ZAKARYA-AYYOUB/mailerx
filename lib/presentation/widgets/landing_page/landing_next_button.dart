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
    return SizedBox(
      width: 250,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4BC8FB),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 26,
          ),
        ),
        onPressed: onPressed,
        child: Text(isLastPage ? getStartedLabel : nextLabel),
      ),
    );
  }
}
