import "package:flutter/material.dart";

Widget buildHeader({
  required BuildContext context,
  bool showBackArrow = true, // To show the back arrow
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    color: const Color(0xFF1E2A36),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: showBackArrow ? () => Navigator.of(context).pop() : null,
          icon: Icon(
            Icons.arrow_back,
            color: showBackArrow ? Colors.white : Colors.transparent,
            size: 30,
          ),
        ),

        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset("assets/images/mailerx_logo.png", height: 40),
            const SizedBox(height: 4),
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: "Mailer"),
                  TextSpan(
                    text: "X",
                    style: TextStyle(color: Color.fromARGB(255, 75, 198, 251)),
                  ),
                ],
              ),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),

        const SizedBox(width: 48),
      ],
    ),
  );
}
