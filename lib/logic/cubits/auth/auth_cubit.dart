import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../services/auth_service.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit(this._authService) : super(const AuthState());

  Future<void> signInWithGoogle() async {
    emit(state.copyWith(status: AuthStatus.loading, error: null));
    try {
      final success = await _authService.signInWithGoogle();
      if (success) {
        emit(state.copyWith(status: AuthStatus.success));
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            error: 'Google sign-in failed',
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          error: e.toString(),
        ),
      );
    }

    emit(state.copyWith(status: AuthStatus.initial));
  }
}
