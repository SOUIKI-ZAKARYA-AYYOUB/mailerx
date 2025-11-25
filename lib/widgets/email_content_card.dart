import 'package:flutter/material.dart';

class EmailContentCard extends StatelessWidget {
  final Map<String, dynamic> email;
  final String selectedLanguage;

  const EmailContentCard({
    super.key,
    required this.email,
    required this.selectedLanguage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2A36),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sender + language
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundImage: AssetImage(
                  email['image'] ?? 'assets/images/sender.png',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  email['sender'] ?? 'Adel Hormozi',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.language,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      selectedLanguage,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 16),

          // Subject
          Text(
            'Subject : ${email['title'] ?? 'Mozi minute: How to Setup pofitshares'}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 16),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 16),

          // Message
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                email['message'] ?? 'No message content',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
