import 'package:flutter/material.dart';

class InboxEmailList extends StatelessWidget {
  final List<Map<String, dynamic>> emails;
  final ValueChanged<Map<String, dynamic>> onEmailTap;

  const InboxEmailList({
    super.key,
    required this.emails,
    required this.onEmailTap,
  });

  @override
  Widget build(BuildContext context) {
    if (emails.isEmpty) {
      return const Center(
        child: Text(
          'No emails found',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: emails.length,
      itemBuilder: (context, index) {
        final email = emails[index];
        final bool isRead = email['isRead'] ?? false;

        return Card(
          color: Colors.white,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: ListTile(
            leading: CircleAvatar(
              radius: 20,
              backgroundImage: AssetImage(
                email['image'] ?? 'assets/images/sender.png',
              ),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    email['sender'] ?? 'Unknown Sender',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: Colors.black,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      email['date'] ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  email['title'] ?? 'No Subject',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: isRead ? Colors.grey : Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  email['message'] != null
                      ? email['message'].split('\n').first
                      : '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
            trailing: isRead
                ? const SizedBox(width: 15)
                : const Icon(
                    Icons.circle,
                    color: Color.fromARGB(255, 30, 42, 54),
                    size: 12,
                  ),
            onTap: () => onEmailTap(email),
          ),
        );
      },
    );
  }
}
