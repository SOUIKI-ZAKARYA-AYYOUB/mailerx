import 'package:flutter/material.dart';
import '../models/email_model.dart';

class EmailTile extends StatelessWidget {
  final EmailModel email;
  final VoidCallback onTap;

  const EmailTile({
    Key? key,
    required this.email,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 1,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Text(
            email.sender.isNotEmpty ? email.sender[0].toUpperCase() : '?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                email.sender.split('<')[0].trim(),
                style: TextStyle(
                  fontWeight: email.isRead ? FontWeight.normal : FontWeight.bold,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              email.formattedDate,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontWeight: email.isRead ? FontWeight.normal : FontWeight.bold,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              email.subject,
              style: TextStyle(
                fontWeight: email.isRead ? FontWeight.normal : FontWeight.bold,
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            SizedBox(height: 4),
            Text(
              email.snippet,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ],
        ),
        trailing: email.isRead ? null : Icon(Icons.mark_email_unread, color: Colors.blue, size: 16),
        onTap: onTap,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}