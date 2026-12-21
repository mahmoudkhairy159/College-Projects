import 'meet_point.dart';
import 'user.dart';

class Request {
  String requestId;
  User passenger;
  int numberOfNeededSeats;
  double endPointLatitude;
  double endPointLongitude;
  MeetPoint meetPoint;
  bool response;
  bool spam = false;
  String? rideId;
  Request({
    required this.requestId,
    required this.passenger,
    required this.numberOfNeededSeats,
    required this.response,
    required this.endPointLatitude,
    required this.endPointLongitude,
    required this.meetPoint,
    this.rideId,
  });
}
