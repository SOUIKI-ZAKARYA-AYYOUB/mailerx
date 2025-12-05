part of 'inbox_cubit.dart';

class InboxState {
  final List<Map<String, dynamic>> emails;
  final String searchQuery;
  final String selectedFilter;
  final bool isLoading;

  const InboxState({
    this.emails = const [],
    this.searchQuery = '',
    this.selectedFilter = 'All',
    this.isLoading = true,
  });

  int get totalEmails => emails.length;

  int get unreadCount =>
      emails.where((e) => !(e['isRead'] ?? false)).length;

  int get readCount =>
      emails.where((e) => e['isRead'] == true).length;

  List<Map<String, dynamic>> get filteredEmails {
    List<Map<String, dynamic>> filtered = emails;

    if (selectedFilter == 'Unread') {
      filtered = filtered.where((e) => !(e['isRead'] ?? false)).toList();
    } else if (selectedFilter == 'Read') {
      filtered = filtered.where((e) => e['isRead'] == true).toList();
    }

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      filtered = filtered.where((email) {
        final sender = (email['sender'] ?? '').toString().toLowerCase();
        return sender.contains(q);
      }).toList();
    }

    return filtered;
  }

  InboxState copyWith({
    List<Map<String, dynamic>>? emails,
    String? searchQuery,
    String? selectedFilter,
    bool? isLoading,
  }) {
    return InboxState(
      emails: emails ?? this.emails,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
