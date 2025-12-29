import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'bulk_outreach_page.dart';
import 'email_details_page.dart';
import 'compose_page.dart';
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
  String selectedCategory = 'Inbox';
  final Set<String> _selectedIds = {};
  bool _hasLoadedInitial = false;
  bool _isFetching = false;
  final ScrollController _scrollController = ScrollController();
  StreamSubscription? _authSub;
  bool get _isSelecting => _selectedIds.isNotEmpty;
  bool get _isDraftView => selectedCategory == 'Drafts';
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
        await _emailProvider.loadLabels(accessToken: token);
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
      await _emailProvider.loadLabels(accessToken: token);
      await _emailProvider.refreshEmails(accessToken: token);
    }
  }

  Future<void> _fetchMoreEmails() async {
    if (!_emailProvider.hasMore || _emailProvider.isFetchingMore) return;
    final authService = context.read<AuthService>();
    final token = await authService.getAccessToken();
    await _emailProvider.fetchMore(accessToken: token);
  }

  void _toggleSelection(String emailId) {
    setState(() {
      if (_selectedIds.contains(emailId)) {
        _selectedIds.remove(emailId);
      } else {
        _selectedIds.add(emailId);
      }
    });
  }

  void _clearSelection() {
    setState(() => _selectedIds.clear());
  }

  Future<void> _bulkArchive() async {
    if (_isDraftView) return;
    final token = await context.read<AuthService>().getAccessToken();
    if (token == null) return;
    await _emailProvider.archiveEmails(
      _selectedIds.toList(),
      accessToken: token,
    );
    _clearSelection();
  }

  Future<void> _bulkTrash() async {
    if (_isDraftView) return;
    final token = await context.read<AuthService>().getAccessToken();
    if (token == null) return;
    await _emailProvider.moveToTrash(_selectedIds.toList(), accessToken: token);
    _clearSelection();
  }

  Future<void> _bulkSpam() async {
    if (_isDraftView) return;
    final token = await context.read<AuthService>().getAccessToken();
    if (token == null) return;
    await _emailProvider.markAsSpam(_selectedIds.toList(), accessToken: token);
    _clearSelection();
  }

  Future<void> _bulkMarkRead(bool unread) async {
    if (_isDraftView) return;
    final token = await context.read<AuthService>().getAccessToken();
    if (token == null) return;
    for (final id in _selectedIds) {
      if (unread) {
        await _emailProvider.markAsUnread(id, accessToken: token);
      } else {
        await _emailProvider.markAsRead(id, accessToken: token);
      }
    }
    _clearSelection();
  }

  Future<void> _bulkStar(bool starred) async {
    if (_isDraftView) return;
    final token = await context.read<AuthService>().getAccessToken();
    if (token == null) return;
    for (final id in _selectedIds) {
      await _emailProvider.toggleStar(id, starred, accessToken: token);
    }
    _clearSelection();
  }

  void _openCompose() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ComposePage()));
  }

  void _openBulkOutreach() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const BulkOutreachPage()));
  }

  Future<void> _toggleStarSingle(String emailId, bool starred) async {
    final token = await context.read<AuthService>().getAccessToken();
    if (token == null) return;
    await _emailProvider.toggleStar(emailId, starred, accessToken: token);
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
      threadId: emailData['threadId'] ?? '',
      subject: emailData['subject'] ?? l10n.noSubject,
      sender: emailData['from'] ?? l10n.unknownSender,
      senderEmail:
          emailData['senderEmail'] ??
          emailData['from'] ??
          'unknown@example.com',
      snippet: emailData['snippet'] ?? '',
      date: timestamp is DateTime ? timestamp : DateTime.now(),
      isRead: !(emailData['unread'] == true),
      labelIds: (emailData['labels'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      hasAttachments: emailData['hasAttachments'] == true,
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
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            heroTag: 'bulkOutreach',
            tooltip: 'Bulk outreach',
            onPressed: _openBulkOutreach,
            child: const Icon(Icons.campaign_outlined),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'compose',
            onPressed: _openCompose,
            child: const Icon(Icons.edit),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<EmailProvider>(
          builder: (context, emailProvider, _) {
            final filteredEmails = _filterEmails(emailProvider);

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
                const SizedBox(height: 6),
                _buildCategoryChips(emailProvider),
                if (_isSelecting) _buildBulkBar(),
                const SizedBox(height: 6),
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
                              final labels = List<String>.from(
                                email['labels'] ?? const <String>[],
                              );
                              final isSelected = _selectedIds.contains(
                                email['id'],
                              );
                              final starred = email['starred'] == true;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                child: Card(
                                  elevation: isSelected ? 4 : 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  color: isSelected
                                      ? Theme.of(
                                          context,
                                        ).colorScheme.primary.withOpacity(0.06)
                                      : null,
                                  child: ListTile(
                                    onLongPress: () =>
                                        _toggleSelection(email['id'] ?? ''),
                                    onTap: _isSelecting
                                        ? () => _toggleSelection(
                                            email['id'] ?? '',
                                          )
                                        : () => _openEmail(context, email),
                                    contentPadding: const EdgeInsets.all(12),
                                    leading: _isSelecting
                                        ? Checkbox(
                                            value: isSelected,
                                            onChanged: (_) => _toggleSelection(
                                              email['id'] ?? '',
                                            ),
                                          )
                                        : CircleAvatar(
                                            backgroundColor: Theme.of(
                                              context,
                                            ).primaryColor.withOpacity(0.1),
                                            child: Text(
                                              (email['from'] ?? '?')
                                                      .toString()
                                                      .isNotEmpty
                                                  ? email['from']
                                                        .toString()
                                                        .substring(0, 1)
                                                        .toUpperCase()
                                                  : '?',
                                              style: TextStyle(
                                                color: Theme.of(
                                                  context,
                                                ).primaryColorDark,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                    title: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            email['from'] ?? l10n.unknownSender,
                                            style: TextStyle(
                                              fontWeight:
                                                  email['unread'] == true
                                                  ? FontWeight.w700
                                                  : FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        if (labels.contains('IMPORTANT'))
                                          const Icon(
                                            Icons.label_important,
                                            size: 16,
                                            color: Colors.deepOrange,
                                          ),
                                      ],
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
                                            color: email['unread'] == true
                                                ? Colors.black
                                                : Colors.grey[700],
                                            fontWeight: email['unread'] == true
                                                ? FontWeight.w700
                                                : FontWeight.w500,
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
                                        if (labels.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 6,
                                            ),
                                            child: Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: labels
                                                  .take(4)
                                                  .map(_buildLabelChip)
                                                  .toList(),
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
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (email['hasAttachments'] == true)
                                              const Padding(
                                                padding: EdgeInsets.only(
                                                  right: 4,
                                                ),
                                                child: Icon(
                                                  Icons.attach_file,
                                                  size: 16,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            IconButton(
                                              padding: EdgeInsets.zero,
                                              visualDensity:
                                                  VisualDensity.compact,
                                              constraints:
                                                  const BoxConstraints(),
                                              icon: Icon(
                                                starred
                                                    ? Icons.star
                                                    : Icons.star_border,
                                                size: 20,
                                                color: starred
                                                    ? const Color(0xFFF59E0B)
                                                    : Colors.grey,
                                              ),
                                              onPressed: () =>
                                                  _toggleStarSingle(
                                                    email['id'] ?? '',
                                                    !starred,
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
                                      ],
                                    ),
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

  List<Map<String, dynamic>> _filterEmails(EmailProvider provider) {
    Iterable<Map<String, dynamic>> result = provider.emails;

    if (selectedCategory == 'Drafts') {
      result = provider.drafts.map(_mapDraftToCard);
    }

    // filter by selectedFilter
    if (selectedFilter == 'Unread') {
      result = result.where((e) => e['unread'] == true);
    } else if (selectedFilter == 'Read') {
      result = result.where((e) => e['unread'] == false);
    }

    // filter by category/label selection
    if (selectedCategory != 'All') {
      result = result.where((email) {
        final labels = List<String>.from(email['labels'] ?? const <String>[]);
        switch (selectedCategory) {
          case 'Inbox':
            return labels.isEmpty || labels.contains('INBOX');
          case 'Starred':
            return labels.contains('STARRED');
          case 'Important':
            return labels.contains('IMPORTANT');
          case 'Archived':
            return !labels.contains('INBOX') &&
                !labels.contains('SPAM') &&
                !labels.contains('TRASH');
          case 'Spam':
            return labels.contains('SPAM');
          case 'Trash':
            return labels.contains('TRASH');
          case 'Drafts':
            return labels.contains('DRAFT');
          default:
            return labels.contains(selectedCategory);
        }
      });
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

  Map<String, dynamic> _mapDraftToCard(Map<String, dynamic> draft) {
    final updatedAt = DateTime.tryParse(draft['updatedAt'] as String? ?? '');
    final formattedDate = updatedAt != null
        ? DateFormat('MMM d').format(updatedAt)
        : '';
    final body = (draft['body'] ?? '').toString();
    return {
      'id': 'draft-${draft['id'] ?? ''}',
      'from': 'Draft',
      'senderEmail': '',
      'subject': draft['subject'] ?? '(Draft)',
      'snippet': body.isNotEmpty ? body : '(Empty draft)',
      'date': formattedDate,
      'timestamp': updatedAt ?? DateTime.now(),
      'unread': false,
      'labels': const ['DRAFT'],
      'hasAttachments': ((draft['attachments'] as String? ?? '').isNotEmpty),
    };
  }

  Widget _buildCategoryChips(EmailProvider provider) {
    final base = <Map<String, String>>[
      {'label': 'Inbox', 'value': 'Inbox'},
      {'label': 'Starred', 'value': 'Starred'},
      {'label': 'Important', 'value': 'Important'},
      {'label': 'Archived', 'value': 'Archived'},
      {'label': 'Spam', 'value': 'Spam'},
      {'label': 'Trash', 'value': 'Trash'},
      {'label': 'Drafts', 'value': 'Drafts'},
      {'label': 'All Mail', 'value': 'All'},
    ];

    final userLabels = provider.labels
        .where((label) => (label.type ?? '') == 'user')
        .map(
          (label) => {
            'label': label.name ?? label.id ?? 'Label',
            'value': label.id ?? (label.name ?? ''),
          },
        )
        .where((entry) => entry['value']!.isNotEmpty)
        .toList();

    final chips = [...base, ...userLabels];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final chip = chips[index];
          final value = chip['value']!;
          final isSelected = selectedCategory == value;
          return ChoiceChip(
            label: Text(chip['label']!),
            selected: isSelected,
            onSelected: (_) {
              setState(() {
                selectedCategory = value;
              });
            },
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: chips.length,
      ),
    );
  }

  Widget _buildBulkBar() {
    final count = _selectedIds.length;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Text('$count selected', style: const TextStyle(fontSize: 13)),
          const Spacer(),
          IconButton(
            tooltip: 'Mark read',
            icon: const Icon(Icons.mark_email_read_outlined),
            onPressed: () => _bulkMarkRead(false),
          ),
          IconButton(
            tooltip: 'Mark unread',
            icon: const Icon(Icons.mark_email_unread_outlined),
            onPressed: () => _bulkMarkRead(true),
          ),
          IconButton(
            tooltip: 'Archive',
            icon: const Icon(Icons.archive_outlined),
            onPressed: _bulkArchive,
          ),
          IconButton(
            tooltip: 'Spam',
            icon: const Icon(Icons.report_gmailerrorred_outlined),
            onPressed: _bulkSpam,
          ),
          IconButton(
            tooltip: 'Trash',
            icon: const Icon(Icons.delete_outline),
            onPressed: _bulkTrash,
          ),
          IconButton(
            tooltip: 'Star',
            icon: const Icon(Icons.star_outline),
            onPressed: () => _bulkStar(true),
          ),
          IconButton(
            tooltip: 'Unstar',
            icon: const Icon(Icons.star_border_outlined),
            onPressed: () => _bulkStar(false),
          ),
          IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.close),
            onPressed: _clearSelection,
          ),
        ],
      ),
    );
  }

  Widget _buildLabelChip(String labelId) {
    final display = _labelName(labelId);
    final color = _labelColor(labelId);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        display,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _labelName(String labelId) {
    switch (labelId) {
      case 'INBOX':
        return 'Inbox';
      case 'STARRED':
        return 'Starred';
      case 'IMPORTANT':
        return 'Important';
      case 'SPAM':
        return 'Spam';
      case 'TRASH':
        return 'Trash';
      case 'DRAFT':
        return 'Draft';
      default:
        return labelId;
    }
  }

  Color _labelColor(String labelId) {
    switch (labelId) {
      case 'INBOX':
        return const Color(0xFF2563EB);
      case 'STARRED':
        return const Color(0xFFF59E0B);
      case 'IMPORTANT':
        return const Color(0xFFEF4444);
      case 'SPAM':
        return const Color(0xFFEF4444);
      case 'TRASH':
        return Colors.grey;
      case 'DRAFT':
        return const Color(0xFF8B5CF6);
      default:
        return Colors.blueGrey;
    }
  }
}
