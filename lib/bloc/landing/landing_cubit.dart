import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mailerx/utils/json_loader.dart';

part 'landing_state.dart';

class LandingPageData {
  final String title;
  final String image;
  final String description;

  const LandingPageData({
    required this.title,
    required this.image,
    required this.description,
  });

  factory LandingPageData.fromJson(Map<String, dynamic> json) {
    return LandingPageData(
      title: json['title'] as String,
      image: json['image'] as String,
      description: json['description'] as String,
    );
  }
}

class LandingCubit extends Cubit<LandingState> {
  LandingCubit() : super(const LandingState());

  Future<void> load(int initialPage) async {
    final data =
        await loadJsonFile('assets/data/landing_pages.json') as List<dynamic>;

    final pages = data
        .map((item) => LandingPageData.fromJson(item as Map<String, dynamic>))
        .toList();

    emit(
      state.copyWith(
        pages: pages,
        currentPage: initialPage,
      ),
    );
  }

  void onPageChanged(int index) {
    emit(state.copyWith(currentPage: index));
  }
}
