import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (emails.isEmpty) {
      return Center(
        child: Text(
          l10n.noEmails,
          style: TextStyle(
            color: isDark
                ? Colors.white.withOpacity(0.6)
                : Colors.grey.shade600,
            fontSize: 16,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: emails.length,
      itemBuilder: (context, index) {
        final email = emails[index];

        final bool isRead = email['isRead'] == true;

        final cardColor = isDark
            ? colorScheme.surface
            : const Color.fromARGB(255, 192, 192, 192);

        final borderColor = isDark
            ? Colors.white.withOpacity(0.05)
            : Colors.black.withOpacity(0.04);

        final titleColor = colorScheme.onSurface;
        final metaTextColor = colorScheme.onSurface.withOpacity(0.7);
        final snippetColor = colorScheme.onSurface.withOpacity(0.6);

        return Card(
          color: cardColor,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: BorderSide(color: borderColor),
          ),
          elevation: isDark ? 0 : 2,
          shadowColor:
              isDark ? Colors.black.withOpacity(0.4) : Colors.black12,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            leading: CircleAvatar(
              radius: 20,
              backgroundImage: AssetImage(
                email['image'] ?? 'assets/images/sender.png',
              ),
              backgroundColor:
                  isDark ? Colors.white10 : Colors.grey.shade200,
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    email['sender'] ?? l10n.unknownSender,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      color: metaTextColor,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      email['date'] ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        color: metaTextColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  email['title'] ?? l10n.noSubject,
                  style: TextStyle(
                    fontWeight:
                        isRead ? FontWeight.w500 : FontWeight.w600,
                    color: isRead ? snippetColor : titleColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  email['message'] != null
                      ? email['message'].toString().split('\n').first
                      : '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: snippetColor,
                  ),
                ),
              ],
            ),
            trailing: isRead
                ? const SizedBox(width: 15)
                : Icon(
                    Icons.circle,
                    color: colorScheme.primary,
                    size: 10,
                  ),
            onTap: () => onEmailTap(email),
          ),
        );
      },
    );
  }
}
