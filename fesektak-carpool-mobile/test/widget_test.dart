import 'package:fe_sektak/models/car.dart';
import 'package:fe_sektak/models/user.dart';
import 'package:fe_sektak/screens/RegisterationScreens/login_screen.dart';
import 'package:fe_sektak/screens/main_screen.dart';
import 'package:fe_sektak/screens/splash_screen.dart';
import 'package:fe_sektak/session/session_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final session = SessionManager();
  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({'other': 'keep'});
    await session.logout();
    await session.getSessionManager();
  });

  test('car fields survive commas and logout clears the active user', () async {
    final car = Car('ABC12345', 'City, Sport', 'Blue', '01234567');
    await session.createSession(
      User(
        id: '7',
        name: 'Test',
        email: 'test@example.org',
        phoneNumber: '01110000000',
        nationalId: '20000000000000',
        car: car,
        rate: 4.5,
        numberOfServices: 2,
        totalReview: 9,
        uPhoto: '',
      ),
      token: 'synthetic-token',
    );
    await session.loadSession();
    expect(session.getUser()!.car!.toList(), car.toList());
    expect(session.token, 'synthetic-token');
    await session.logout();
    expect(session.getUser(), isNull);
    expect(session.isLoggin(), isFalse);
    expect((await SharedPreferences.getInstance()).getString('other'), 'keep');
  });

  test('a late unauthorized response cannot clear a newer sign-in', () async {
    var expired = 0;
    session.onExpired = () => expired++;
    addTearDown(() => session.onExpired = null);
    await session.createSession(User(id: '7'), token: 'new-token');
    await session.expire('previous-token');
    expect(session.token, 'new-token');
    expect(expired, 0);
    await session.expire('new-token');
    await session.expire('new-token');
    await session.loadSession();
    expect(session.isLoggin(), isFalse);
    expect(expired, 1);
  });

  test('legacy unsigned sessions require a fresh login', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('user', List.filled(10, 'old'));
    await session.getSessionManager();
    await session.loadSession();
    expect(prefs.containsKey('user'), isFalse);
    expect(session.isLoggin(), isFalse);
  });

  test('invalid secure data returns to signed out state', () async {
    FlutterSecureStorage.setMockInitialValues({'fesektak.session': 'invalid'});
    await session.loadSession();
    expect(session.isLoggin(), isFalse);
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
        await session.createSession(User(id: '7'), token: 'synthetic-token');
      }
      await tester.pumpWidget(
        MaterialApp(
          home: SplashScreen(),
          routes: {
            LoginScreen.id: (_) => Text('login'),
            MainPage.id: (_) => Text('home'),
          },
        ),
      );
      await tester.pump();
      await tester.pump(Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text(signedIn ? 'home' : 'login'), findsOneWidget);
      if (signedIn) expect(session.getUser()!.car, isNull);
    });
  }
}
