import 'package:get_it/get_it.dart';
import 'data/databases/app_database.dart';
import 'data/repositories/user_repository.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  // Database
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // Repositories
  sl.registerLazySingleton<UserRepository>(() => UserRepository(sl<AppDatabase>()));
}
