import 'dart:convert';

import 'api_caller.dart';

class RequestApi {
  create({userData, requestData}) async {
    var body = {
      'meetPointLatitude': requestData['meetPointLatitude'].toString(),
      'meetPointLongitude': requestData['meetPointLongitude'].toString(),
      'endPointLatitude': requestData['endPointLatitude'].toString(),
      'endPointLongitude': requestData['endPointLongitude'].toString(),
      'numberOfNeededSeats': requestData['numberOfNeededSeats'].toString(),
      'time': apiTime(requestData['time']),
      'userId': userData['userId'],
    };
    var response = await apiRequest('POST', 'request', body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  reject({requestData}) async {
    var body = {'requestId': requestData['requestId'].toString()};
    var response = await apiRequest('PUT', 'rejectRequest', body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  delete({requestData}) async {
    var response = await apiRequest(
      'DELETE',
      'request?requestId=${requestData['requestId']}',
    );
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  getAll({userData, requestData}) async {
    var response = await apiRequest(
      'GET',
      'allRequests?userId=${userData['userId']}',
    );
    if (response.statusCode != 200) {
      throw Exception('Could not load requests.');
    } else {
      return modelCreator.getRequestsFromJson(
        jsonDecode(response.body)['requests'],
      );
    }
  }

  acceptRequest({rideData, requestData}) async {
    var body = {
      'requestId': requestData['requestId'],
      'rideId': rideData['rideId'],
    };
    var response = await apiRequest('PUT', 'acceptRequest', body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      return jsonDecode(response.body)['status'];
    }
  }

  sendRequest({rideData, requestData}) async {
    var body = {
      'requestId': requestData['requestId'],
      'rideId': rideData['rideId'],
    };
    var response = await apiRequest('PUT', 'sendRequest', body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      return jsonDecode(response.body)['status'];
    }
  }

  update({requestData}) async {
    var body = {
      'requestId': requestData['requestId'].toString(),
      'meetPointLatitude': requestData['meetPointLatitude'].toString(),
      'meetPointLongitude': requestData['meetPointLongitude'].toString(),
      'endPointLatitude': requestData['endPointLatitude'].toString(),
      'endPointLongitude': requestData['endPointLongitude'].toString(),
      'numberOfNeededSeats': requestData['numberOfNeededSeats'].toString(),
      'time': apiTime(requestData['time']),
    };
    var response = await apiRequest('PUT', 'request', body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  cancel({requestData, userData}) async {
    var body = {
      'userId': userData['userId'].toString(),
      'requestId': requestData['requestId'].toString(),
    };
    var response = await apiRequest('PUT', 'cancelRequest', body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }
}
