import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mailerx/presentation/screens/intro_page.dart';
import 'package:mailerx/presentation/themes/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'logic/services/auth_service.dart';
import 'email_provider.dart';
import 'logic/cubits/theme/theme_cubit.dart';
import 'locale/locale_provider.dart';
import 'l10n/app_localizations.dart';
import 'service_locator.dart';
import 'logic/cubits/user/user_cubit.dart';
import 'logic/cubits/auth/auth_cubit.dart';
import 'config/backend_config.dart';
import 'data/repositories/user_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await setupLocator();
  runApp(const MailerXApp());
}

class MailerXApp extends StatelessWidget {
  const MailerXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => EmailProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(
            create: (context) => AuthCubit(context.read<AuthService>()),
          ),
          BlocProvider(
            create: (context) => UserCubit(
              UserRepository(
                baseUrl: backendBaseUrl,
                tokenProvider: () =>
                    context.read<AuthService>().getFirebaseIdToken(),
              ),
            ),
          ),
        ],
        child: Builder(
          builder: (context) {
            final locale = context.watch<LocaleProvider>().locale;
            final themeMode = context.watch<ThemeCubit>().state;

            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'MailerX',
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              locale: locale,
              localeResolutionCallback: (deviceLocale, supportedLocales) {
                if (locale.languageCode.isNotEmpty) return locale;
                if (deviceLocale == null) return supportedLocales.first;
                return supportedLocales.firstWhere(
                  (loc) => loc.languageCode == deviceLocale.languageCode,
                  orElse: () => supportedLocales.first,
                );
              },
              supportedLocales: LocaleProvider.supportedLocales,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
                AppLocalizations.delegate,
              ],
              home: const IntroPage(),
            );
          },
        ),
      ),
    );
  }
}
