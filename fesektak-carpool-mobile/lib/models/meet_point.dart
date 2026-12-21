import 'package:material_ui/material_ui.dart';

class MeetPoint {
  double latitude;
  double longitude;
  TimeOfDay meetingTime;
  MeetPoint({
    required this.latitude,
    required this.longitude,
    required this.meetingTime,
  });
}
