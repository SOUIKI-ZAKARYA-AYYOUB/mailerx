import 'package:flutter_bloc/flutter_bloc.dart';

part 'email_detail_state.dart';

enum EmailAction { none, summarize, reply }

class EmailDetailCubit extends Cubit<EmailDetailState> {
  EmailDetailCubit() : super(const EmailDetailState());

  void selectAction(EmailAction action) {
    emit(state.copyWith(activeAction: action));
  }

  void selectLanguage(String language) {
    emit(state.copyWith(selectedLanguage: language));
  }
}
