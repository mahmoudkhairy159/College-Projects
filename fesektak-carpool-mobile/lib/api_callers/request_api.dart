import 'dart:convert';
import 'api_caller.dart';
import 'package:http/http.dart' as http;

class RequestApi {
  create({userData, requestData}) async {
    var body = {
      'meetPointLatitude': requestData['meetPointLatitude'].toString(),
      'meetPointLongitude': requestData['meetPointLongitude'].toString(),
      'endPointLatitude': requestData['endPointLatitude'].toString(),
      'endPointLongitude': requestData['endPointLongitude'].toString(),
      'numberOfNeededSeats': requestData['numberOfNeededSeats'].toString(),
      'time': apiTime(requestData['time']),
      'userId': userData['userId']
    };
    var response = await http.post(Uri.encodeFull(URL + 'request'),
        headers: {"Accept": "application/json"}, body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  reject({requestData}) async {
    var body = {
      'requestId': requestData['requestId'].toString(),
    };
    var response = await http.put(Uri.encodeFull(URL + 'rejectRequest'),
        headers: {"Accept": "application/json"}, body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  delete({requestData}) async {
    var response = await http.delete(
        Uri.encodeFull(URL + 'request?requestId=${requestData['requestId']}'),
        headers: {"Accept": "application/json"});
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  getAll({userData, requestData}) async {
    var response = await http.get(
        Uri.encodeFull(URL + 'allRequests?userId=${userData['userId']}'),
        headers: {"Accept": "application/json"});
    if (response.statusCode != 200) {
      return null;
    } else {
      return modelCreator.getRequestsFromJson(jsonDecode(response.body)['requests']);
    }
  }

  acceptRequest({rideData, requestData}) async {
    var body = {
      'requestId': requestData['requestId'],
      'rideId': rideData['rideId'],
    };
    var response = await http.put(Uri.encodeFull(URL + 'acceptRequest'),
        headers: {"Accept": "application/json"}, body: body);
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
    var response = await http.put(Uri.encodeFull(URL + 'sendRequest'),
        headers: {"Accept": "application/json"}, body: body);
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
    var response = await http.put(Uri.encodeFull(URL + 'request'),
        headers: {"Accept": "application/json"}, body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }
  cancel({requestData,userData}) async {
    var body = {
      'userId' : userData['userId'].toString(),
      'requestId': requestData['requestId'].toString(),
    };
    var response = await http.put(Uri.encodeFull(URL + 'cancelRequest'),
        headers: {"Accept": "application/json"}, body: body);
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }
}
