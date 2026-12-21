import 'dart:io';

import 'package:fe_sektak/session/session_manager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fe_sektak/api_callers/api_caller.dart';
import 'package:fe_sektak/api_callers/notification_api.dart';
import 'package:fe_sektak/api_callers/request_api.dart';
import 'package:fe_sektak/api_callers/ride_api.dart';
import 'package:fe_sektak/api_callers/user_api.dart';
import 'package:fe_sektak/api_callers/review_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('driver and passenger complete a booking against Laravel', () async {
    final port = int.parse(Platform.environment['FE_SEKTAK_TEST_PORT']!);
    await HttpOverrides.runZoned(() async {
      FlutterSecureStorage.setMockInitialValues({});
      final sessions = SessionManager();
      final accounts = <int, dynamic>{};
      Future<void> signIn(int id) async {
        final account = accounts[id];
        await sessions.createSession(account['data'], token: account['token']);
      }

      final users = UserApi();
      expect((await apiRequest('GET', 'allRides?userId=1')).statusCode, 401);
      final rides = RideApi();
      final requests = RequestApi();
      final alerts = NotificationApi();
      for (int id = 1; id <= 2; id++) {
        final credentials = {
          'name': 'Test $id',
          'email': 'test$id@gmail.com',
          'phoneNumber': '0110000000$id',
          'nationalId': '2000000000000$id',
          'password': 'example+&123',
          'licenceId': id == 1 ? '12345678' : '',
        };
        expect(
          await users.register(
            userData: credentials,
            carData: {
              'carLicenseId': id == 1 ? 'ABC12345' : '',
              'carModel': 'Sedan',
              'color': 'Blue',
            },
          ),
          'done',
        );
        final login = await users.login(userData: credentials);
        expect(login['type'], 'User');
        accounts[id] = login;
      }
      await signIn(1);
      final driver = {'userId': '1'};
      final passenger = {'userId': '2'};
      final trip = {
        'endPointLatitude': 30.1,
        'endPointLongitude': 31.1,
        'time': TimeOfDay(hour: 8, minute: 5),
      };
      expect(
        await rides.create(
          userData: driver,
          rideData: {
            ...trip,
            'startPointLatitude': 30,
            'startPointLongitude': 31,
            'availableSeats': 3,
          },
        ),
        'done',
      );
      await signIn(2);
      expect(
        (await apiRequest('GET', 'allRides?userId=1')).statusCode,
        anyOf(403, 404),
      );
      expect(
        await requests.create(
          userData: passenger,
          requestData: {
            ...trip,
            'meetPointLatitude': 30,
            'meetPointLongitude': 31,
            'numberOfNeededSeats': 2,
          },
        ),
        'done',
      );
      final request = (await requests.getAll(userData: passenger)).single;
      final req = {'requestId': request.requestId};
      final offers = await rides.getAvailableRides(requestData: req);
      final offer = offers.first.single;
      expect(offer.driver.car.carModel, 'Sedan');
      expect(
        (await users.getById(userData: passenger)).uPhoto,
        startsWith('https://'),
      );
      expect(offer.rideTime.minute, 5);
      final ride = {'rideId': offer.rideId};
      expect(
        await requests.sendRequest(rideData: ride, requestData: req),
        'done',
      );
      await signIn(1);
      expect(
        await requests.acceptRequest(rideData: ride, requestData: req),
        'done',
      );
      expect(
        await requests.acceptRequest(rideData: ride, requestData: req),
        'unAvailable',
      );
      await signIn(2);
      expect(
        await requests.sendRequest(rideData: ride, requestData: req),
        'unAvailable',
      );
      final accepted = await rides.getAvailableRides(requestData: req);
      expect(accepted.first.single.rideId, offer.rideId);
      expect(accepted.last, offers.last);
      await signIn(1);
      final booked = (await rides.getAll(userData: driver)).single;
      expect(booked.availableSeats, 1);
      expect(booked.requests.single.response, isTrue);
      await signIn(2);
      expect(await alerts.getUnReadNotificationsCount(userData: passenger), 1);
      expect(
        (await alerts.getAll(userData: passenger)).single.eventId,
        request.requestId,
      );
      expect(await alerts.getUnReadNotificationsCount(userData: passenger), 0);
      expect(
        await requests.cancel(userData: passenger, requestData: req),
        'done',
      );
      await signIn(1);
      expect((await rides.getAll(userData: driver)).single.availableSeats, 3);
      await signIn(2);
      expect(
        await ReviewApi().create(userData: {...driver, 'rate': 4}),
        'done',
      );
      expect((await users.getById(userData: driver)).totalReview, 4.0);
      await users.logout();
      expect(sessions.token, isNull);
      await signIn(2);
      expect((await apiRequest('GET', 'allRequests?userId=2')).statusCode, 401);
      expect(sessions.isLoggin(), isFalse);
    }, findProxyFromEnvironment: (uri, environment) => 'PROXY 127.0.0.1:$port');
  });
}
