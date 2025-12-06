import 'package:equatable/equatable.dart';
import '../../../data/models/local_user.dart';

abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final LocalUser user;
  const UserLoaded(this.user);

  @override
  List<Object?> get props => [user];

  int get remainingAi =>
      user.aiLimit - user.aiUsed < 0 ? 0 : user.aiLimit - user.aiUsed;
  int get remainingTranslate =>
      user.translationLimit - user.translationUsed < 0
          ? 0
          : user.translationLimit - user.translationUsed;
  int get remainingReply =>
      user.replyLimit - user.replyUsed < 0
          ? 0
          : user.replyLimit - user.replyUsed;
  int get remainingSummary =>
      user.summaryLimit - user.summaryUsed < 0
          ? 0
          : user.summaryLimit - user.summaryUsed;
}

class UserError extends UserState {
  final String message;
  const UserError(this.message);

  @override
  List<Object?> get props => [message];
}
