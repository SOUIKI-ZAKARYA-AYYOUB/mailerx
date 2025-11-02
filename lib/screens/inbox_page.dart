import 'package:flutter/material.dart';

import 'package:mailerx/screens/email_details_page.dart';
import 'package:mailerx/screens/profile_page.dart';

import 'package:mailerx/utils/json_loader.dart';

import 'package:mailerx/widgets/header_widget.dart';
import 'package:mailerx/widgets/filter_buttons.dart';
import 'package:mailerx/widgets/search_bar_widget.dart';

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

  List<Map<String, dynamic>> emails = [];
  String selectedFilter = 'All';
  bool firstTime = true;

  @override
  void initState() {
    super.initState();
    loadEmails();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadEmails() async {
    final List<dynamic> data = await loadJsonFile(
      'assets/data/fake_emails_data.json',
    );
    setState(() {
      emails = List<Map<String, dynamic>>.from(data);
    });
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
            FilterButtons(
              selectedFilter: selectedFilter,
              totalEmails: emails.length,
              unreadCount: emails.where((e) => !(e['isRead'] ?? false)).length,
              readCount: emails.where((e) => e['isRead'] == true).length,
              onFilterSelected: (filter) {
                setState(() {
                  firstTime = false;
                  selectedFilter = filter;
                });
              },
            ),
            const SizedBox(height: 10),
            Expanded(child: _buildEmailList()),
          ],
        ),
      ),
    );
  }

  void _onEmailTap(Map<String, dynamic> email) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => EmailDetailPage(email: email)),
    );
  }

  Widget _buildEmailList() {
    if (emails.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    List<Map<String, dynamic>> filteredEmails;
    if (selectedFilter == "Unread") {
      filteredEmails = emails
          .where((email) => !(email['isRead'] ?? false))
          .toList();
    } else if (selectedFilter == "Read") {
      filteredEmails = emails
          .where((email) => email['isRead'] == true)
          .toList();
    } else {
      filteredEmails = emails;
    }

    if (searchQuery.isNotEmpty) {
      filteredEmails = filteredEmails.where((email) {
        final sender = (email['sender'] ?? '').toLowerCase();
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
                email['image'] ?? "assets/images/sender.png",
              ),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    email['sender'] ?? "Unknown Sender",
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
                      email['date'] ?? "",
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
                  email['title'] ?? "No Subject",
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
            onTap: () {
              _onEmailTap(email);
            },
          ),
        );
      },
    );
  }
}
