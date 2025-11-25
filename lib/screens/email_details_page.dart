import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:mailerx/widgets/header_widget.dart';
import 'package:mailerx/bloc/email_detail/email_detail_cubit.dart';
import 'package:mailerx/widgets/email_ai_actions_row.dart';
import 'package:mailerx/widgets/email_content_card.dart';

class EmailDetailPage extends StatelessWidget {
  final Map<String, dynamic> email;

  const EmailDetailPage({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EmailDetailCubit(),
      child: _EmailDetailView(email: email),
    );
  }
}

class _EmailDetailView extends StatelessWidget {
  final Map<String, dynamic> email;

  const _EmailDetailView({required this.email});

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocConsumer<EmailDetailCubit, EmailDetailState>(
          listenWhen: (prev, curr) =>
              prev.activeAction != curr.activeAction ||
              prev.selectedLanguage != curr.selectedLanguage,
          listener: (context, state) {
            if (state.activeAction == EmailAction.summarize) {
              _showSnack(context, 'Summarizing email...');
            } else if (state.activeAction == EmailAction.reply) {
              _showSnack(context, 'Opening reply...');
            } else if (prevLangChanged(prev: state, context: context)) {
              // we handle language changes directly in onLanguageSelected below,
              // so this block can stay empty or be removed if we prefer
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                buildHeader(context: context, showBackArrow: true),

                EmailAiActionsRow(
                  state: state,
                  onActionSelected: (action) =>
                      context.read<EmailDetailCubit>().selectAction(action),
                  onLanguageSelected: (lang) {
                    context.read<EmailDetailCubit>().selectLanguage(lang);
                    _showSnack(context, 'Translating to $lang...');
                  },
                ),

                Expanded(
                  child: EmailContentCard(
                    email: email,
                    selectedLanguage: state.selectedLanguage,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // helper to detect language change if we want to react here later
  bool prevLangChanged({
    required EmailDetailState prev,
    required BuildContext context,
  }) {
    // left intentionally simple / unused for now
    return false;
  }
}
