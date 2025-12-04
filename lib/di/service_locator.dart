import 'package:get_it/get_it.dart';

import '../data/databases/user_database.dart';
import '../data/repositories/user_repository.dart';
import '../logic/cubits/user/user_cubit.dart';
import '../services/ai_service.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  if (!getIt.isRegistered<UserDatabase>()) {
    getIt.registerLazySingleton<UserDatabase>(() => UserDatabase.instance);
  }

  if (!getIt.isRegistered<UserRepository>()) {
    getIt.registerLazySingleton<UserRepository>(
      () => UserRepository(getIt<UserDatabase>()),
    );
  }

  if (!getIt.isRegistered<UserCubit>()) {
    getIt.registerLazySingleton<UserCubit>(
      () => UserCubit(getIt<UserRepository>()),
    );
  }

  if (!getIt.isRegistered<AIService>()) {
    getIt.registerLazySingleton<AIService>(
      () => AIService(userCubit: getIt<UserCubit>()),
    );
  }

  // Ensure the local database is ready before the UI builds.
  await getIt<UserDatabase>().database;
}
