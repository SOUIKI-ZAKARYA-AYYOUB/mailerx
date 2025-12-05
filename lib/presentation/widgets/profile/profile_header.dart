import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String username;
  final String email;
  final String imgPath;

  const ProfileHeader({
    super.key,
    required this.username,
    required this.email,
    required this.imgPath,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final nameColor = isDark ? Colors.white : const Color(0xFF1E2A36);
    final emailColor = isDark ? Colors.white : Colors.grey[600];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 45,
          backgroundImage: AssetImage(imgPath),
          backgroundColor: Colors.grey[200],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                username,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: nameColor,
                ),
                maxLines: 3,
                softWrap: true,
              ),
              const SizedBox(height: 6),
              Text(
                email,
                style: TextStyle(
                  fontSize: 18,
                  color: emailColor,
                ),
                softWrap: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
