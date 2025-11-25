part of 'email_detail_cubit.dart';

class EmailDetailState {
  final EmailAction activeAction;
  final String selectedLanguage;

  const EmailDetailState({
    this.activeAction = EmailAction.none,
    this.selectedLanguage = 'English',
  });

  EmailDetailState copyWith({
    EmailAction? activeAction,
    String? selectedLanguage,
  }) {
    return EmailDetailState(
      activeAction: activeAction ?? this.activeAction,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
    );
  }
}
