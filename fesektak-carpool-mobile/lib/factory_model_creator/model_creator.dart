import 'package:fe_sektak/models/car.dart';
import 'package:fe_sektak/models/meet_point.dart';
import 'package:fe_sektak/models/notification.dart';
import 'package:fe_sektak/models/request.dart';
import 'package:fe_sektak/models/ride.dart';
import 'package:fe_sektak/models/user.dart';
import 'package:flutter/material.dart';

class ModelCreator {
  bool _flag(dynamic value) => value == true || value == 1 || value == '1';

  User getUserFromJson(json) {
    return new User(
      id: json['id'].toString(),
      nationalId: json['nationalId'],
      name: json['name'],
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      rate: double.parse(json['profile']['rate'].toString()),
      numberOfServices: int.parse(json['profile']['services'].toString()),
      totalReview: double.parse(json['profile']['totalReview'].toString()),
      car: json['car'] == null || json['car'] == 'null' ? null : getCarFromJson(json['car']),
      uPhoto: json['profile']['picture'].toString(),
    );
  }

  Car getCarFromJson(json) {
    return Car(
      json['license'],
      json['carModel'],
      json['color'],
      json['userLicense'],
    );
  }

  List<CustomNotification> getNotificationsFromJson(json) {
    List<CustomNotification> notifications = new List<CustomNotification>();
    json['notifications'].forEach((notification) {
      notifications.add(CustomNotification(
          notifyingUser: notification['data']['user'].toString(),
          eventId: notification['data']['requestId'] == null
              ? notification['data']['rideId'].toString()
              : notification['data']['requestId'].toString(),
          type: notification['type'].split('\\')[2],
          readAt: notification['read_at'] != null
              ? DateTime.parse(notification['read_at'])
              : null,
          createdAt: DateTime.parse(notification['created_at'])));
    });
    return notifications;
  }

  TimeOfDay getTime(time) {
    List<String> array = time.toString().split(':');
    return TimeOfDay(hour: int.parse(array[0]), minute: int.parse(array[1]));
  }

  List<Ride> getRidesFromJson(json) {
    List<Ride> rides = new List<Ride>();
    json.forEach((ride) {
      rides.add(new Ride(
          startPointLatitude: double.parse(ride['startPointLatitude'].toString()),
          startPointLongitude: double.parse(ride['startPointLongitude'].toString()),
          endPointLatitude: double.parse(ride['destinationLatitude'].toString()),
          endPointLongitude: double.parse(ride['destinationLongitude'].toString()),
          availableSeats: int.parse(ride['availableSeats'].toString()),
          rideTime: getTime(ride['time']),
          rideId: ride['id'].toString(),
          available: _flag(ride['available']),
          driver: User(id: ride['user_id'].toString())));
    });
    return rides;
  }

  List<Request> getRequestsFromJson(json) {
    List<Request> returnedRequests = new List<Request>();
    json.forEach((request) {
      returnedRequests.add(new Request(
        requestId: request['id'].toString(),
        rideId: request['ride_id'].toString(),
        passenger: User(id: request['user_id'].toString()),
        response: _flag(request['response']),
        meetPoint: getMeetPointFromJson(request),
        endPointLatitude: double.parse(request['destinationLatitude'].toString()),
        endPointLongitude: double.parse(request['destinationLongitude'].toString()),
        numberOfNeededSeats: int.parse(request['neededSeats'].toString()),
      ));
    });
    return returnedRequests;
  }

  MeetPoint getMeetPointFromJson(json) {
    return new MeetPoint(
      latitude: double.parse(json['meetPointLatitude'].toString()),
      longitude: double.parse(json['meetPointLongitude'].toString()),
      meetingTime: getTime(json['time']),
    );
  }
}
