import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'email_details_page.dart';
import 'profile_page.dart';
import '../../email_provider.dart';
import '../../logic/services/auth_service.dart';
import '../../data/models/email_model.dart';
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
  bool _hasLoadedInitial = false;
  bool _isFetching = false;
  final ScrollController _scrollController = ScrollController();
  StreamSubscription? _authSub;
  @override
  void initState() {
    super.initState();
    selectedFilter = 'All';
    _emailProvider = context.read<EmailProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialEmails();
    });
    _scrollController.addListener(_onScroll);
    _authSub = context.read<AuthService>().user.listen((user) {
      if (user != null) {
        _loadInitialEmails(force: true);
      }
    });
  }

  Future<void> _loadInitialEmails({bool force = false}) async {
    if (_isFetching) return;
    if (_hasLoadedInitial && !force) return;
    _isFetching = true;
    try {
      final authService = context.read<AuthService>();
      final userCubit = context.read<UserCubit>();
      await authService.ensureInitialized();
      final email = authService.email;
      if (email == null || email.isEmpty) return;
      final name = authService.displayName ?? 'User';
      await _emailProvider.setAccount(email);
      final token = await authService.getAccessToken();
      if (token != null) {
        await userCubit.loadOrCreate(name: name, email: email);
        await _emailProvider.refreshEmails(accessToken: token);
        _hasLoadedInitial = true;
      }
    } finally {
      _isFetching = false;
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _fetchMoreEmails();
    }
  }

  Future<void> _refreshEmails() async {
    final authService = context.read<AuthService>();
    final userCubit = context.read<UserCubit>();
    await authService.ensureInitialized();
    final email = authService.email;
    if (email == null || email.isEmpty) return;
    final name = authService.displayName ?? 'User';
    await _emailProvider.setAccount(email);
    await userCubit.loadOrCreate(name: name, email: email);
    final token = await authService.getAccessToken();
    if (token != null) {
      await _emailProvider.refreshEmails(accessToken: token);
    }
  }

  Future<void> _fetchMoreEmails() async {
    if (!_emailProvider.hasMore || _emailProvider.isFetchingMore) return;
    final authService = context.read<AuthService>();
    final token = await authService.getAccessToken();
    await _emailProvider.fetchMore(accessToken: token);
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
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
    final timestamp = emailData['timestamp'];
    final email = EmailModel(
      id: emailData['id'] ?? '',
      subject: emailData['subject'] ?? l10n.noSubject,
      sender: emailData['from'] ?? l10n.unknownSender,
      senderEmail:
          emailData['senderEmail'] ??
          emailData['from'] ??
          'unknown@example.com',
      snippet: emailData['snippet'] ?? '',
      date: timestamp is DateTime ? timestamp : DateTime.now(),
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
        await context.read<EmailProvider>().markAsRead(
          email.id,
          accessToken: token,
        );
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
                    child:
                        emailProvider.isLoading && emailProvider.emails.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            controller: _scrollController,
                            children: const [
                              SizedBox(height: 200),
                              Center(child: CircularProgressIndicator()),
                            ],
                          )
                        : filteredEmails.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            controller: _scrollController,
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
                            physics: const AlwaysScrollableScrollPhysics(),
                            controller: _scrollController,
                            itemCount:
                                filteredEmails.length +
                                (emailProvider.isFetchingMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index >= filteredEmails.length) {
                                return const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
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
                                          email['subject'] ?? l10n.noSubject,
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
