import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'email_details_page.dart';
import 'profile_page.dart';
import '../../email_provider.dart';
import '../../services/auth_service.dart';
import '../../models/email_model.dart';
import '../widgets/header/header_widget.dart';
import '../widgets/inbox/filter_buttons.dart';
import '../widgets/inbox/search_bar_widget.dart';
import '../../l10n/app_localizations.dart';
import '../../logic/cubits/user/user_cubit.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  final TextEditingController _searchController = TextEditingController();
  late EmailProvider _emailProvider;
  late String selectedFilter;
  @override
  void initState() {
    super.initState();
    selectedFilter = 'All';
    _emailProvider = context.read<EmailProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialEmails();
    });
  }

  Future<void> _loadInitialEmails() async {
    final authService = context.read<AuthService>();
    final userCubit = context.read<UserCubit>();
    final name = authService.displayName ?? 'User';
    final email = authService.email ?? 'user@example.com';
    await userCubit.loadOrCreate(name: name, email: email);
    final token = await authService.getAccessToken();
    await _emailProvider.fetchEmails(
      accessToken: token,
    );
  }

  Future<void> _refreshEmails() async {
    final authService = context.read<AuthService>();
    final userCubit = context.read<UserCubit>();
    final name = authService.displayName ?? 'User';
    final email = authService.email ?? 'user@example.com';
    await userCubit.loadOrCreate(name: name, email: email);
    final token = await authService.getAccessToken();
    await _emailProvider.fetchEmails(
      accessToken: token,
      append: true,
      maxResults: 20,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openProfile(BuildContext context) {
    _searchController.clear();
    final authService = context.read<AuthService>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfilePage(
          username: authService.displayName ?? 'User',
          email: authService.email ?? 'user@example.com',
        ),
      ),
    );
  }

  void _openEmail(BuildContext context, Map<String, dynamic> emailData) {
    // Convert map to EmailModel
    final l10n = AppLocalizations.of(context);
    final email = EmailModel(
      id: emailData['id'] ?? '',
      subject: emailData['subject'] ?? l10n.noSubject,
      sender: emailData['from'] ?? l10n.unknownSender,
      senderEmail: emailData['from'] ?? 'unknown@example.com',
      snippet: emailData['snippet'] ?? '',
      date: DateTime.now(),
      isRead: !(emailData['unread'] == true),
    );
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => EmailDetailPage(email: email)));

    // Mark as read in Gmail and update local state with a fresh token
    () async {
      final authService = context.read<AuthService>();
      final token = await authService.getAccessToken();
      if (token != null && email.id.isNotEmpty) {
        await context
            .read<EmailProvider>()
            .markAsRead(email.id, accessToken: token);
      }
    }();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Consumer<EmailProvider>(
          builder: (context, emailProvider, _) {
            final filteredEmails = _filterEmails(emailProvider.emails);

            return Column(
              children: [
                buildHeader(context: context, showBackArrow: false),
                const SizedBox(height: 10),
                SearchBarWidget(
                  controller: _searchController,
                  searchQuery: '',
                  profileImagePath: 'assets/images/profile.png',
                  onSearchChanged: (value) {
                    setState(() {});
                  },
                  onProfileTap: () => _openProfile(context),
                ),
                const SizedBox(height: 10),
                FilterButtons(
                  selectedFilter: selectedFilter,
                  totalEmails: emailProvider.emails.length,
                  unreadCount: emailProvider.emails
                      .where((e) => e['unread'] == true)
                      .length,
                  readCount: emailProvider.emails
                      .where((e) => e['unread'] == false)
                      .length,
                  onFilterSelected: (filter) {
                    setState(() {
                      selectedFilter = filter;
                    });
                  },
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshEmails,
                    child: emailProvider.isLoading
                        ? ListView(
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 200),
                              Center(child: CircularProgressIndicator()),
                            ],
                          )
                        : filteredEmails.isEmpty
                        ? ListView(
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.3,
                              ),
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.mail_outline,
                                      size: 64,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      l10n.noEmails,
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics:
                                const AlwaysScrollableScrollPhysics(),
                            itemCount: filteredEmails.length,
                            itemBuilder: (context, index) {
                              final email = filteredEmails[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Card(
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(12),
                                    title: Text(
                                      email['from'] ?? l10n.unknownSender,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(
                                          email['subject'] ??
                                              l10n.noSubject,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          email['snippet'] ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          email['date'] ?? '',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        if (email['unread'] != false)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF4F46E5),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      ],
                                    ),
                                    onTap: () => _openEmail(context, email),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _filterEmails(List<Map<String, dynamic>> emails) {
    Iterable<Map<String, dynamic>> result = emails;

    // filter by selectedFilter
    if (selectedFilter == 'Unread') {
      result = result.where((e) => e['unread'] == true);
    } else if (selectedFilter == 'Read') {
      result = result.where((e) => e['unread'] == false);
    }

    // filter by search query
    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((email) {
        return (email['from'] ?? '').toString().toLowerCase().contains(query) ||
            (email['subject'] ?? '').toString().toLowerCase().contains(query) ||
            (email['snippet'] ?? '').toString().toLowerCase().contains(query);
      });
    }

    return result.toList();
  }
}
