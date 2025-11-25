part of 'intro_cubit.dart';

class IntroState {
  final double logoOpacity;
  final double titleOpacity;
  final bool shouldNavigate;

  const IntroState({
    this.logoOpacity = 0.0,
    this.titleOpacity = 0.0,
    this.shouldNavigate = false,
  });

  IntroState copyWith({
    double? logoOpacity,
    double? titleOpacity,
    bool? shouldNavigate,
  }) {
    return IntroState(
      logoOpacity: logoOpacity ?? this.logoOpacity,
      titleOpacity: titleOpacity ?? this.titleOpacity,
      shouldNavigate: shouldNavigate ?? this.shouldNavigate,
    );
  }
}
