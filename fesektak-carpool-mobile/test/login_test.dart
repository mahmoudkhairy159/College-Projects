import 'dart:convert';
import 'dart:io';

import 'package:fe_sektak/api_callers/user_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'sign-in posts encoded credentials and handles a failed retry',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final credentials = {
        'email': 'a+b@example.org',
        'password': 'abc+&=#123',
      };
      int attempts = 0;
      server.listen((request) async {
        if (request.method == 'GET') {
          request.response.statusCode = 503;
          request.response.write('Service unavailable');
          await request.response.close();
          return;
        }
        expect(request.method, 'POST');
        expect(request.uri.query, isEmpty);
        expect(request.headers.value('Accept'), 'application/json');
        final form = await utf8.decoder.bind(request).join();
        expect(Uri.splitQueryString(form), credentials);
        if (++attempts == 1) {
          request.response.write(
            jsonEncode({
              'token': 'synthetic-token',
              'user': {
                'id': 1,
                'email': credentials['email'],
                'profile': {'rate': 0, 'totalReview': 0, 'services': 0},
              },
            }),
          );
        } else {
          request.response.statusCode = 503;
          request.response.write('Service unavailable');
        }
        await request.response.close();
      });
      await HttpOverrides.runZoned(
        () async {
          final users = UserApi();
          final success = await users.login(userData: credentials);
          expect(success['type'], 'User');
          expect(success['data'].email, credentials['email']);
          expect(await users.getById(userData: {'userId': 1}), isNull);
          expect((await users.login(userData: credentials))['type'], 'Error');
        },
        findProxyFromEnvironment: (uri, env) =>
            'PROXY 127.0.0.1:${server.port}',
      );
    },
  );
}
