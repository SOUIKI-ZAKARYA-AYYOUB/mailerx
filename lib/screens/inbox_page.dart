import 'package:flutter/material.dart';
import 'package:mailerx/email_provider.dart';
import 'package:mailerx/models/email_model.dart';
import 'package:mailerx/screens/email_details_page.dart';
import 'package:mailerx/screens/profile_page.dart';
import 'package:mailerx/services/auth_service.dart';
import 'package:mailerx/widgets/header_widget.dart';
import 'package:mailerx/widgets/filter_buttons.dart';
import 'package:mailerx/widgets/search_bar_widget.dart';
import 'package:mailerx/email_tile.dart';
import 'package:provider/provider.dart';

class InboxPage extends StatefulWidget {
  final String username;
  final String email;
  final String imgPath;
  const InboxPage({
    super.key,
    required this.username,
    required this.email,
    this.imgPath = "assets/images/profile.png",
  });

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = "";

  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthService>();
      context.read<EmailProvider>().fetchEmails(auth);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emailProvider = context.watch<EmailProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(context: context, showBackArrow: false),
            const SizedBox(height: 10),
            SearchBarWidget(
              controller: _searchController,
              searchQuery: searchQuery,
              profileImagePath: widget.imgPath,
              onSearchChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              onProfileTap: () {
                _searchController.clear();
                setState(() {
                  searchQuery = "";
                });
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(
                      username: widget.username,
                      email: widget.email,
                      imgPath: widget.imgPath,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            FilterButtons(
              selectedFilter: selectedFilter,
              totalEmails: emailProvider.emails.length,
              unreadCount: emailProvider.emails.where((e) => !e.isRead).length,
              readCount: emailProvider.emails.where((e) => e.isRead).length,
              onFilterSelected: (filter) {
                setState(() {
                  selectedFilter = filter;
                });
              },
            ),
            const SizedBox(height: 10),
            Expanded(child: _buildEmailList(emailProvider)),
          ],
        ),
      ),
    );
  }

  Future<void> _onEmailTap(EmailModel email) async {
    final auth = context.read<AuthService>();
    final provider = context.read<EmailProvider>();
    await provider.markAsRead(email.id, auth);

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EmailDetailPage(
          email: email,
        ),
      ),
    );
  }

  Widget _buildEmailList(EmailProvider emailProvider) {
    if (emailProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (emailProvider.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emailProvider.error!,
              style: const TextStyle(color: Colors.redAccent),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                final auth = context.read<AuthService>();
                emailProvider.fetchEmails(auth);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    List<EmailModel> filteredEmails;
    if (selectedFilter == "Unread") {
      filteredEmails = emailProvider.emails
          .where((email) => !email.isRead)
          .toList();
    } else if (selectedFilter == "Read") {
      filteredEmails = emailProvider.emails
          .where((email) => email.isRead)
          .toList();
    } else {
      filteredEmails = emailProvider.emails;
    }

    if (searchQuery.isNotEmpty) {
      filteredEmails = filteredEmails.where((email) {
        final sender = email.sender.toLowerCase();
        return sender.contains(searchQuery);
      }).toList();
    }

    if (filteredEmails.isEmpty) {
      return const Center(
        child: Text(
          "No emails found",
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: filteredEmails.length,
      itemBuilder: (context, index) {
        final email = filteredEmails[index];
        return EmailTile(
          email: email,
          onTap: () => _onEmailTap(email),
        );
      },
    );
  }
}
