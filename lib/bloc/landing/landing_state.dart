part of 'landing_cubit.dart';

class LandingState {
  final int currentPage;
  final List<LandingPageData> pages;

  const LandingState({
    this.currentPage = 0,
    this.pages = const [],
  });

  LandingState copyWith({
    int? currentPage,
    List<LandingPageData>? pages,
  }) {
    return LandingState(
      currentPage: currentPage ?? this.currentPage,
      pages: pages ?? this.pages,
    );
  }
}
