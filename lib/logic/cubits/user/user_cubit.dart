import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/local_user.dart';
import '../../../data/repositories/user_repository.dart';

part 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit(this._repository) : super(const UserState());

  final UserRepository _repository;

  Future<void> initUser({
    String name = 'MailerX User',
    String email = 'user@mailx.app',
  }) async {
    emit(state.copyWith(status: UserStatus.loading, message: null));
    try {
      final user = await _repository.getOrCreateUser(name: name, email: email);
      emit(
        state.copyWith(
          status: UserStatus.done,
          user: user,
          isBlocked: user.hasReachedLimit,
          message: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: UserStatus.error,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> refreshUser() async {
    try {
      final user = await _repository.resetIfNeeded();
      emit(
        state.copyWith(
          status: UserStatus.done,
          user: user,
          isBlocked: user.hasReachedLimit,
          message: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: UserStatus.error,
          message: e.toString(),
        ),
      );
    }
  }

  Future<bool> consumeAiCredit() async {
    try {
      final refreshed = await _repository.resetIfNeeded();
      if (refreshed.hasReachedLimit) {
        emit(
          state.copyWith(
            status: UserStatus.done,
            user: refreshed,
            isBlocked: true,
            message: 'AI limit reached. Upgrade to continue.',
          ),
        );
        return false;
      }

      final updated = await _repository.incrementAiUsage();
      emit(
        state.copyWith(
          status: UserStatus.done,
          user: updated,
          isBlocked: updated.hasReachedLimit,
          message: null,
        ),
      );
      return true;
    } on AiLimitReachedException catch (e) {
      emit(
        state.copyWith(
          status: UserStatus.done,
          isBlocked: true,
          message: e.message,
        ),
      );
      return false;
    } catch (e) {
      emit(
        state.copyWith(
          status: UserStatus.error,
          message: e.toString(),
        ),
      );
      return false;
    }
  }

  Future<void> registerOrUpdateUser({
    required String name,
    required String email,
  }) async {
    emit(state.copyWith(status: UserStatus.loading, message: null));
    try {
      final existing = await _repository.getUser();
      if (existing == null) {
        await initUser(name: name, email: email);
        return;
      }

      final updated = await _repository.updateUser(
        existing.copyWith(name: name, email: email),
      );
      emit(
        state.copyWith(
          status: UserStatus.done,
          user: updated,
          isBlocked: updated.hasReachedLimit,
          message: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: UserStatus.error,
          message: e.toString(),
        ),
      );
    }
  }

  Future<void> upgradePlan({
    required String plan,
    required int aiLimit,
  }) async {
    emit(state.copyWith(status: UserStatus.loading, message: null));
    try {
      final upgraded = await _repository.upgradePlan(
        plan: plan,
        aiLimit: aiLimit,
      );
      emit(
        state.copyWith(
          status: UserStatus.done,
          user: upgraded,
          isBlocked: upgraded.hasReachedLimit,
          message: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: UserStatus.error,
          message: e.toString(),
        ),
      );
    }
  }
}
