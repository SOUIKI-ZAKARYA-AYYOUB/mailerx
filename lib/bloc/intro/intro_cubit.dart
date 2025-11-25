import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'intro_state.dart';

class IntroCubit extends Cubit<IntroState> {
  IntroCubit() : super(const IntroState());

  void start() {
    // Logo
    Timer(const Duration(milliseconds: 300), () {
      emit(state.copyWith(logoOpacity: 1.0));
    });

    // Title
    Timer(const Duration(seconds: 1), () {
      emit(state.copyWith(titleOpacity: 1.0));
    });

    // Navigation
    Timer(const Duration(seconds: 3), () {
      emit(state.copyWith(shouldNavigate: true));
    });
  }
}
