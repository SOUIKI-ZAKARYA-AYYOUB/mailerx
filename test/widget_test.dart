// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mailerx/main.dart';
import 'package:mailerx/di/service_locator.dart';
import 'package:mailerx/logic/cubits/user/user_cubit.dart';

void main() {
  testWidgets('MailerX app boots', (WidgetTester tester) async {
    WidgetsFlutterBinding.ensureInitialized();
    await setupLocator();
    final userCubit = getIt<UserCubit>();
    await userCubit.initUser();

    await tester.pumpWidget(MailerXApp(userCubit: userCubit));
    await tester.pumpAndSettle();

    expect(find.text('MailerX'), findsWidgets);
  });
}
