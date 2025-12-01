import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:mailerx/screens/email_details_page.dart';
import 'package:mailerx/screens/profile_page.dart';

import 'package:mailerx/widgets/header_widget.dart';
import 'package:mailerx/widgets/filter_buttons.dart';
import 'package:mailerx/widgets/search_bar_widget.dart';
import 'package:mailerx/email_provider.dart';
import 'package:mailerx/services/auth_service.dart';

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
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    // Fetch emails after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchEmails();
    });
  }

  void _fetchEmails() {
    if (!_hasInitialized) {
      _hasInitialized = true;
      final emailProvider = context.read<EmailProvider>();
      final authService = context.read<AuthService>();
      emailProvider.fetchEmails(authService);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            Consumer<EmailProvider>(
              builder: (context, emailProvider, _) {
                return FilterButtons(
                  selectedFilter: selectedFilter,
                  totalEmails: emailProvider.emails.length,
                  unreadCount: emailProvider.emails
                      .where((e) => !e.isRead)
                      .length,
                  readCount: emailProvider.emails.where((e) => e.isRead).length,
                  onFilterSelected: (filter) {
                    setState(() {
                      selectedFilter = filter;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 10),
            Expanded(child: _buildEmailList()),
          ],
        ),
      ),
    );
  }

  void _onEmailTap(String messageId) {
    context.read<EmailProvider>().loadEmailBody(
      messageId,
      context.read<AuthService>(),
    );

    final email = context.read<EmailProvider>().emails.firstWhere(
      (e) => e.id == messageId,
      orElse: () => throw Exception('Email not found'),
    );

    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => EmailDetailPage(email: email)),
    );
  }

  Widget _buildEmailList() {
    return Consumer<EmailProvider>(
      builder: (context, emailProvider, _) {
        if (emailProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (emailProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  emailProvider.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    _fetchEmails();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (emailProvider.emails.isEmpty) {
          return const Center(
            child: Text(
              "No emails found",
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          );
        }

        List<dynamic> filteredEmails = List.from(emailProvider.emails);

        if (selectedFilter == "Unread") {
          filteredEmails = filteredEmails
              .where((email) => !email.isRead)
              .toList();
        } else if (selectedFilter == "Read") {
          filteredEmails = filteredEmails
              .where((email) => email.isRead)
              .toList();
        }

        if (searchQuery.isNotEmpty) {
          filteredEmails = filteredEmails.where((email) {
            final sender = (email.sender).toLowerCase();
            final subject = (email.subject).toLowerCase();
            final query = searchQuery.toLowerCase();
            return sender.contains(query) || subject.contains(query);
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

            return Card(
              color: Colors.white,
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 20,
                  child: Text(
                    email.sender.isNotEmpty
                        ? email.sender[0].toUpperCase()
                        : "?",
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.blue,
                ),
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        email.sender,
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
                          email.formattedDate,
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
                      email.subject,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: email.isRead ? Colors.grey : Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      email.snippet,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
                trailing: email.isRead
                    ? const SizedBox(width: 15)
                    : const Icon(
                        Icons.circle,
                        color: Color.fromARGB(255, 30, 42, 54),
                        size: 12,
                      ),
                onTap: () {
                  _onEmailTap(email.id);
                },
              ),
            );
          },
        );
      },
    );
  }
}
