import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mailerx/utils/json_loader.dart';

part 'inbox_state.dart';

class InboxCubit extends Cubit<InboxState> {
  InboxCubit() : super(const InboxState());

  Future<void> loadEmails() async {
    final data =
        await loadJsonFile('assets/data/fake_emails_data.json') as List<dynamic>;

    emit(
      state.copyWith(
        emails: List<Map<String, dynamic>>.from(data),
        isLoading: false,
      ),
    );
  }

  void updateSearch(String query) {
    emit(state.copyWith(searchQuery: query.toLowerCase()));
  }

  void clearSearch() {
    emit(state.copyWith(searchQuery: ''));
  }

  void changeFilter(String filter) {
    emit(state.copyWith(selectedFilter: filter));
  }
}
