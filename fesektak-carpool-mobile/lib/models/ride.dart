import 'package:fe_sektak/models/request.dart';
import 'package:fe_sektak/models/user.dart';
import 'package:material_ui/material_ui.dart';

class Ride {
  String rideId;
  User driver;
  List<Request> requests;
  double startPointLatitude;
  double startPointLongitude;
  double endPointLatitude;
  double endPointLongitude;
  int availableSeats;
  TimeOfDay rideTime;
  bool available;
  bool spam = false;
  Ride({
    required this.rideId,
    required this.driver,
    List<Request>? requests,
    required this.startPointLatitude,
    required this.startPointLongitude,
    required this.endPointLatitude,
    required this.endPointLongitude,
    required this.availableSeats,
    required this.rideTime,
    required this.available,
  }) : requests = requests ?? [];
}
