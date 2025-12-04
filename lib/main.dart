import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'di/service_locator.dart';
import 'email_provider.dart';
import 'logic/cubits/user/user_cubit.dart';
import 'screens/intro_page.dart';
import 'services/auth_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();

  final userCubit = getIt<UserCubit>();
  await userCubit.initUser();

  runApp(MailerXApp(userCubit: userCubit));
}

class MailerXApp extends StatelessWidget {
  const MailerXApp({super.key, required this.userCubit});

  final UserCubit userCubit;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(
          create: (_) => EmailProvider(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<UserCubit>.value(value: userCubit),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'MailerX',
          theme: AppTheme.light,
          home: const IntroPage(),
        ),
      ),
    );
  }
}
