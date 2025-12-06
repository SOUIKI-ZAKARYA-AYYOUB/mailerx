import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/local_user.dart';
import '../../../data/repositories/user_repository.dart';
import 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  final UserRepository _repo;
  UserCubit(this._repo) : super(UserLoading());

  Future<void> loadOrCreate({
    required String name,
    required String email,
    int freeLimit = 30,
  }) async {
    emit(UserLoading());
    try {
      final existing = await _repo.getUserByEmail(email);
      if (existing != null) {
        final ensured = await _repo.ensurePeriod(existing);
        // Guarantee minimum limits of 10/10/10 and total 30.
        const minLimit = 10;
        final patched = ensured.copyWith(
          name: ensured.name != name ? name : ensured.name,
          email: ensured.email != email ? email : ensured.email,
          translationLimit:
              ensured.translationLimit < minLimit ? minLimit : ensured.translationLimit,
          replyLimit: ensured.replyLimit < minLimit ? minLimit : ensured.replyLimit,
          summaryLimit:
              ensured.summaryLimit < minLimit ? minLimit : ensured.summaryLimit,
          aiLimit: (ensured.translationLimit < minLimit ? minLimit : ensured.translationLimit) +
              (ensured.replyLimit < minLimit ? minLimit : ensured.replyLimit) +
              (ensured.summaryLimit < minLimit ? minLimit : ensured.summaryLimit),
        );
        if (patched != ensured) {
          await _repo.updateUser(patched);
          emit(UserLoaded(patched));
        } else {
          emit(UserLoaded(ensured));
        }
        return;
      }

      final now = DateTime.now();
      const translationLimit = 10;
      const replyLimit = 10;
      const summaryLimit = 10;

      final newUser = LocalUser(
        name: name,
        email: email,
        plan: 'free',
        aiUsed: 0,
        aiLimit: translationLimit + replyLimit + summaryLimit,
        translationUsed: 0,
        translationLimit: translationLimit,
        replyUsed: 0,
        replyLimit: replyLimit,
        summaryUsed: 0,
        summaryLimit: summaryLimit,
        createdAt: now,
        periodStart: now,
      );
      final created = await _repo.createUser(newUser);
      emit(UserLoaded(created));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> incrementUsage(AiTool tool) async {
    if (state is! UserLoaded) return;
    try {
      final user = (state as UserLoaded).user;
      final updated = await _repo.incrementUsage(user, tool);
      emit(UserLoaded(updated));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  bool canUseAI(AiTool tool) {
    if (state is! UserLoaded) return true; // allow while loading/new user
    final user = (state as UserLoaded).user;
    switch (tool) {
      case AiTool.translate:
        return user.translationUsed < user.translationLimit;
      case AiTool.reply:
        return user.replyUsed < user.replyLimit;
      case AiTool.summarize:
        return user.summaryUsed < user.summaryLimit;
    }
  }

  Future<void> upgradePlan({
    required String planName,
    required int translationLimit,
    required int replyLimit,
    required int summaryLimit,
  }) async {
    if (state is! UserLoaded) return;
    emit(UserLoading());
    try {
      final user = (state as UserLoaded).user;
      final updated = await _repo.upgradePlan(
        user: user,
        planName: planName,
        translationLimit: translationLimit,
        replyLimit: replyLimit,
        summaryLimit: summaryLimit,
      );
      emit(UserLoaded(updated));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }
}
