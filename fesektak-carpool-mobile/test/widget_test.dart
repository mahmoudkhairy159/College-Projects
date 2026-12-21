import 'package:fe_sektak/models/car.dart';
import 'package:fe_sektak/models/user.dart';
import 'package:fe_sektak/screens/RegisterationScreens/login_screen.dart';
import 'package:fe_sektak/screens/main_screen.dart';
import 'package:fe_sektak/screens/splash_screen.dart';
import 'package:fe_sektak/session/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final session = SessionManager();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await session.getSessionManager();
  });

  test('car fields survive commas and logout clears the active user', () async {
    final car = Car('ABC12345', 'City, Sport', 'Blue', '01234567');
    session.createSession(User(
        id: '7',
        name: 'Test',
        email: 'test@example.org',
        phoneNumber: '01110000000',
        nationalId: '20000000000000',
        car: car,
        rate: 4.5,
        numberOfServices: 2,
        totalReview: 9,
        uPhoto: ''));
    session.loadSession();
    expect(session.getUser().car.toList(), car.toList());
    await session.sharedPreferences.setString('other', 'keep');
    session.logout();
    expect(session.getUser(), isNull);
    expect(session.isLoggin(), isFalse);
    expect(session.sharedPreferences.getString('other'), 'keep');
  });

  test('reads previously saved car lists without separator spaces', () async {
    await session.sharedPreferences.setStringList('user', [
      '7',
      '2',
      'Test',
      'test@example.org',
      '01110000000',
      '4',
      '1',
      '4',
      '[ABC12345, City, Blue, 01234567]',
      'null'
    ]);
    session.loadSession();
    expect(session.getUser().car.color, 'Blue');
  });

  test('invalid session data returns to signed out state', () async {
    await session.sharedPreferences
        .setStringList('user', List.filled(10, 'invalid'));
    session.loadSession();
    expect(session.isLoggin(), isFalse);
    expect(session.getUser(), isNull);
  });

  testWidgets('closing splash early cancels navigation', (tester) async {
    await tester.pumpWidget(MaterialApp(home: SplashScreen()));
    await tester.pumpWidget(SizedBox());
    await tester.pump(Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  for (final signedIn in [false, true]) {
    testWidgets('splash routes once with signedIn=$signedIn', (tester) async {
      if (signedIn) {
        await session.sharedPreferences.setStringList('user', [
          '7',
          '2',
          'Test',
          'test@example.org',
          '01110000000',
          '0',
          '0',
          '0',
          '[null, null, null, null]',
          'null'
        ]);
      }
      await tester.pumpWidget(MaterialApp(home: SplashScreen(), routes: {
        LoginScreen.id: (_) => Text('login'),
        MainPage.id: (_) => Text('home'),
      }));
      await tester.pump();
      await tester.pump(Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text(signedIn ? 'home' : 'login'), findsOneWidget);
      if (signedIn) expect(session.getUser().car, isNull);
    });
  }
}
