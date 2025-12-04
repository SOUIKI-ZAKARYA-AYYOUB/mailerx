part of 'user_cubit.dart';

enum UserStatus { loading, done, error }

class UserState {
  final UserStatus status;
  final LocalUser? user;
  final String? message;
  final bool isBlocked;

  const UserState({
    this.status = UserStatus.loading,
    this.user,
    this.message,
    this.isBlocked = false,
  });

  UserState copyWith({
    UserStatus? status,
    LocalUser? user,
    String? message,
    bool? isBlocked,
  }) {
    return UserState(
      status: status ?? this.status,
      user: user ?? this.user,
      message: message,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}
