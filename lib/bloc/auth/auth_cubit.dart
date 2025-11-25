import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthState());

  Future<void> signInWithGoogle() async {
    emit(state.copyWith(status: AuthStatus.loading));

    // TODO: replace with real Google sign-in
    await Future.delayed(const Duration(milliseconds: 500));

    emit(state.copyWith(status: AuthStatus.success));
  }
}
