import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:fe_sektak/session/session_manager.dart';

import 'api_caller.dart';

class UserApi {
  register({userData, carData}) async {
    Map<String, dynamic> body = {
      'name': userData['name'].toString(),
      'email': userData['email'].toString(),
      'password': userData['password'],
      'phoneNumber': userData['phoneNumber'].toString(),
      'nationalId': userData['nationalId'].toString(),
    };
    if (carData['carLicenseId'] != '' || userData['licenceId'] != '') {
      body.addAll({
        'car[license]': carData['carLicenseId'].toString(),
        'car[model]': carData['carModel'],
        'car[color]': carData['color'],
        'car[userLicense]': userData['licenceId'].toString(),
      });
    }
    var response = await apiRequest(
      'POST',
      'register',
      body: body,
      authenticated: false,
    );
    var convertDataToJson = jsonDecode(response.body);
    if ('done' == convertDataToJson['status']) {
      return convertDataToJson['status'];
    } else {
      return errorCreator.getRegisterErrorsFromJson(
        convertDataToJson['details'],
      );
    }
  }

  delete({userData}) async {
    var response = await apiRequest(
      'DELETE',
      'user?userId=${userData['userId']}',
    );
    if (response.statusCode != 200) {
      return null;
    } else {
      var convertDataToJson = jsonDecode(response.body);
      return convertDataToJson['status'];
    }
  }

  login({userData}) async {
    const failure = {
      'type': 'Error',
      'data': 'Could not sign in. Please try again.',
    };
    try {
      final response = await apiRequest(
        'POST',
        'login',
        authenticated: false,
        body: {'email': userData['email'], 'password': userData['password']},
      ).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return failure;
      final result = jsonDecode(utf8.decode(response.bodyBytes));
      if (result['error'] != null) {
        return {'type': 'Error', 'data': result['error']};
      }
      if (result['user'] == null ||
          result['token'] is! String ||
          result['token'].isEmpty)
        return failure;
      return {
        'type': 'User',
        'token': result['token'],
        'data': modelCreator.getUserFromJson(result['user']),
      };
    } on TimeoutException {
      return failure;
    } on SocketException {
      return failure;
    } on http.ClientException {
      return failure;
    } on FormatException {
      return failure;
    }
  }

  update({userData}) async {
    var body = {
      'user_id': userData['userId'],
      'name': userData['name'],
      'password': userData['password'],
      'phoneNumber': userData['phoneNumber'],
    };
    if (userData['carLicenseId'] != 'null' && userData['carLicenseId'] != '') {
      body.addAll({
        'car[license]': userData['carLicenseId'].toString(),
        'car[model]': userData['carModel'],
        'car[color]': userData['carColor'],
        'car[userLicense]': userData['licenseId'].toString(),
      });
    }
    var response = await apiRequest('PUT', 'user', body: body);
    var convertDataToJson = jsonDecode(response.body);
    if ('done' == convertDataToJson['status']) {
      return convertDataToJson['status'];
    } else {
      return errorCreator.getEditProfileErrorsFromJson(
        convertDataToJson['details'],
      );
    }
  }

  getById({userData}) async {
    var response = await apiRequest('GET', 'user?userId=${userData['userId']}');
    if (response.statusCode != 200) return null;
    return modelCreator.getUserFromJson(jsonDecode(response.body));
  }

  sendUserLocation({userData, rideData}) async {
    var body = {
      'rideId': rideData['rideId'].toString(),
      'userId': userData['userId'].toString(),
      'locationLatitude': userData['locationLatitude'].toString(),
      'locationLongitude': userData['locationLongitude'].toString(),
    };
    await apiRequest('POST', 'userLocation', body: body);
  }

  updateProfilePicture({userData}) async {
    if (userData['image'] == null) {
      return 'undone';
    }
    final response = await apiRequest(
      'POST',
      'updateProfilePicture',
      body: {'userId': userData['userId']},
      image: userData['image'].path,
    );
    if (response.statusCode != 200) return 'undone';
    return jsonDecode(response.body)['status'];
  }

  Future<void> logout() async {
    try {
      await apiRequest('POST', 'logout');
    } on Exception {
      // Offline logout must still clear local credentials.
    } finally {
      await SessionManager().logout();
    }
  }
}
