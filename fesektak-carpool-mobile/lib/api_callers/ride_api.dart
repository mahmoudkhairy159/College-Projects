import 'dart:convert';

import 'package:fe_sektak/models/request.dart';
import 'package:fe_sektak/models/ride.dart';
import 'package:fe_sektak/models/user.dart';
import 'package:material_ui/material_ui.dart';

import 'api_caller.dart';
import 'user_api.dart';

class RideApi {
  create({userData, rideData}) async {
    var body = {
      'userId': userData['userId'],
      'startPointLatitude': rideData['startPointLatitude'].toString(),
      'startPointLongitude': rideData['startPointLongitude'].toString(),
      'endPointLatitude': rideData['endPointLatitude'].toString(),
      'endPointLongitude': rideData['endPointLongitude'].toString(),
      'availableSeats': rideData['availableSeats'].toString(),
      'time': apiTime(rideData['time']),
    };
    var response = await apiRequest('POST', 'ride', body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  delete({rideData}) async {
    var response = await apiRequest(
      'DELETE',
      'ride?rideId=${rideData['rideId']}',
    );
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  TimeOfDay getTime(time) {
    List<String> array = time.toString().split(':');
    return TimeOfDay(hour: int.parse(array[0]), minute: int.parse(array[1]));
  }

  getAvailableRides({userData, requestData}) async {
    var response = await apiRequest(
      'GET',
      'availableRides?requestId=${requestData['requestId']}',
    );
    if (response.statusCode != 200) {
      throw Exception('Could not load rides.');
    } else {
      var convertDataToJson = jsonDecode(response.body);
      List<Ride> returnedRides = modelCreator.getRidesFromJson(
        convertDataToJson['rides'],
      );
      for (int index = 0; index < returnedRides.length; index++) {
        User? user = await new UserApi().getById(
          userData: {'userId': returnedRides[index].driver.id},
        );
        if (user == null) throw Exception('Could not load driver.');
        returnedRides[index].driver = user;
      }
      return [returnedRides, convertDataToJson['price'].toString()];
    }
  }

  getAll({userData, requestData}) async {
    var response = await apiRequest(
      'GET',
      'allRides?userId=${userData['userId']}',
    );
    if (response.statusCode != 200) {
      throw Exception('Could not load rides.');
    }
    var convertDataToJson = jsonDecode(response.body);
    List<Ride> returnedRides = modelCreator.getRidesFromJson(
      convertDataToJson['rides'],
    );
    for (int index = 0; index < returnedRides.length; index++) {
      if (convertDataToJson['rides'][index]['requests'] != null) {
        List<Request> requests = modelCreator.getRequestsFromJson(
          convertDataToJson['rides'][index]['requests'],
        );
        for (
          int requestIndex = 0;
          requestIndex < requests.length;
          requestIndex++
        ) {
          User? user = await UserApi().getById(
            userData: {
              'userId': requests[requestIndex].passenger.id.toString(),
            },
          );
          if (user == null) throw Exception('Could not load passenger.');
          requests[requestIndex].passenger = user;
        }
        returnedRides[index].requests = requests;
      }
    }
    return returnedRides;
  }

  update({userData, rideData, requestData}) async {
    var body = {
      'rideId': rideData['rideId'],
      'startPointLatitude': rideData['startPointLatitude'].toString(),
      'startPointLongitude': rideData['startPointLongitude'].toString(),
      'endPointLatitude': rideData['endPointLatitude'].toString(),
      'endPointLongitude': rideData['endPointLongitude'].toString(),
      'availableSeats': rideData['availableSeats'].toString(),
      'time': apiTime(rideData['time']),
      'available': rideData['available'] ? 1.toString() : 0.toString(),
    };
    var response = await apiRequest('PUT', 'ride', body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  cancel({userData, rideData, requestData}) async {
    var body = {'rideId': rideData['rideId']};
    var response = await apiRequest('PUT', 'cancelRide', body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }
}
