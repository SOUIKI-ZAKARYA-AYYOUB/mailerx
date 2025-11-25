import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mailerx/screens/email_details_page.dart';
import 'package:mailerx/screens/profile_page.dart';

import 'package:mailerx/bloc/inbox/inbox_cubit.dart';

import 'package:mailerx/widgets/header_widget.dart';
import 'package:mailerx/widgets/filter_buttons.dart';
import 'package:mailerx/widgets/search_bar_widget.dart';
import 'package:mailerx/widgets/inbox_email_list.dart';

class InboxPage extends StatelessWidget {
  final String username;
  final String email;
  final String imgPath;

  const InboxPage({
    super.key,
    required this.username,
    required this.email,
    this.imgPath = 'assets/images/profile.png',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InboxCubit()..loadEmails(),
      child: _InboxView(
        username: username,
        email: email,
        imgPath: imgPath,
      ),
    );
  }
}

class _InboxView extends StatefulWidget {
  final String username;
  final String email;
  final String imgPath;

  const _InboxView({
    required this.username,
    required this.email,
    required this.imgPath,
  });

  @override
  State<_InboxView> createState() => _InboxViewState();
}

class _InboxViewState extends State<_InboxView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openProfile(BuildContext context) {
    _searchController.clear();
    context.read<InboxCubit>().clearSearch();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfilePage(
          username: widget.username,
          email: widget.email,
          imgPath: widget.imgPath,
        ),
      ),
    );
  }

  void _openEmail(BuildContext context, Map<String, dynamic> email) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EmailDetailPage(email: email),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: BlocBuilder<InboxCubit, InboxState>(
          builder: (context, state) {
            return Column(
              children: [
                buildHeader(context: context, showBackArrow: false),
                const SizedBox(height: 10),
                SearchBarWidget(
                  controller: _searchController,
                  searchQuery: state.searchQuery,
                  profileImagePath: widget.imgPath,
                  onSearchChanged: (value) =>
                      context.read<InboxCubit>().updateSearch(value),
                  onProfileTap: () => _openProfile(context),
                ),
                const SizedBox(height: 10),
                FilterButtons(
                  selectedFilter: state.selectedFilter,
                  totalEmails: state.totalEmails,
                  unreadCount: state.unreadCount,
                  readCount: state.readCount,
                  onFilterSelected: (filter) =>
                      context.read<InboxCubit>().changeFilter(filter),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: state.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : InboxEmailList(
                          emails: state.filteredEmails,
                          onEmailTap: (email) => _openEmail(context, email),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
