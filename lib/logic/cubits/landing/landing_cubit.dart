import 'package:flutter_bloc/flutter_bloc.dart';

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
}

const List<LandingPageData> _defaultLandingPages = [
  LandingPageData(
    title: 'Your Inbox is a Mess.\nWe\'ll Clean It Up',
    image: 'assets/images/img1.png',
    description:
        'MailerX helps busy families and professionals manage their emails in seconds, not hours.',
  ),
  LandingPageData(
    title: 'Translate Emails Instantly',
    image: 'assets/images/img2.png',
    description:
        'Seamlessly translate any email to any language. Communicate with anyone, anywhere.',
  ),
  LandingPageData(
    title: 'Generate Smart Replies',
    image: 'assets/images/img3.png',
    description:
        'Get professional, context-aware email replies drafted for you in one click.',
  ),
  LandingPageData(
    title: 'Summarize Long Email Threads',
    image: 'assets/images/img4.png',
    description:
        'Cut through the noise and get concise summaries of long email threads instantly.',
  ),
];

class LandingCubit extends Cubit<LandingState> {
  LandingCubit() : super(const LandingState());

  Future<void> load(int initialPage) async {
    emit(
      state.copyWith(
        pages: _defaultLandingPages,
        currentPage: initialPage,
      ),
    );
  }

  void onPageChanged(int index) {
    emit(state.copyWith(currentPage: index));
  }
}
