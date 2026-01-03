import 'package:get_it/get_it.dart';
import 'data/databases/app_database.dart';

final sl = GetIt.instance;

Future<void> setupLocator() async {
  // Database
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
}
