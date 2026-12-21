import 'package:fe_sektak/screens/MeetingScreens/meetTime_screen.dart';
import 'package:fe_sektak/screens/MeetingScreens/location_poll.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ride events accept numeric and text coordinates', () {
    final point = driverPosition({
      'locationLatitude': 30,
      'locationLongitude': '31.25',
    });
    expect(point!.latitude, 30.0);
    expect(point.longitude, 31.25);
    expect(
      driverPosition({'locationLatitude': 'NaN', 'locationLongitude': 31}),
      isNull,
    );
    expect(driverPosition({}), isNull);
  });

  testWidgets('location polling waits between samples', (tester) async {
    final poll = LocationPoll();
    bool? ready;
    poll.wait(const Duration(seconds: 5)).then((value) => ready = value);
    await tester.pump(const Duration(seconds: 4));
    expect(ready, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(ready, isTrue);
    poll.cancel();
  });

  testWidgets('leaving a ride cancels pending and future samples', (
    tester,
  ) async {
    final poll = LocationPoll();
    final pending = poll.wait(const Duration(seconds: 10));
    poll.cancel();
    expect(await pending, isFalse);
    expect(await poll.wait(const Duration(seconds: 10)), isFalse);
    poll.cancel();
  });
}
