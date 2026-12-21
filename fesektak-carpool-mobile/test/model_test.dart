import 'package:fe_sektak/factory_model_creator/model_creator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final models = ModelCreator();
  for (final flags in [
    [true, false],
    [1, 0],
    ['1', '0'],
  ]) {
    test('decodes coordinates, seats and flags $flags', () {
      final common = {
        'id': 1,
        'user_id': 2,
        'destinationLatitude': 30,
        'destinationLongitude': 31.5,
        'time': '08:05:00',
      };
      final ride = models.getRidesFromJson([
        {
          ...common,
          'startPointLatitude': 30,
          'startPointLongitude': 31,
          'availableSeats': '2',
          'available': flags.first,
        },
      ]).single;
      expect(ride.available, isTrue);
      expect(ride.availableSeats, 2);
      expect(ride.startPointLatitude, 30.0);
      final request = models.getRequestsFromJson([
        {
          ...common,
          'meetPointLatitude': '30.5',
          'meetPointLongitude': 31,
          'neededSeats': 1,
          'response': flags.last,
        },
      ]).single;
      expect(request.response, isFalse);
      expect(request.meetPoint.latitude, 30.5);
      expect(request.meetPoint.meetingTime.minute, 5);
    });
  }
}
