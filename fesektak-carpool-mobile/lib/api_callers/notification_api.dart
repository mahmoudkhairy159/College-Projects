import 'dart:convert';

import 'api_caller.dart';

class NotificationApi {
  getUnReadNotificationsCount({userData}) async {
    var response = await apiRequest(
      'GET',
      'getUnReadNotificationsCount?userId=${userData['userId'].toString()}',
    );
    if (response.statusCode != 200)
      throw Exception('Could not load notifications.');
    var convertDataToJson = jsonDecode(response.body);
    return convertDataToJson['count'];
  }

  getAll({userData}) async {
    var response = await apiRequest(
      'GET',
      'notifications?userId=${userData['userId'].toString()}',
    );
    if (response.statusCode != 200)
      throw Exception('Could not load notifications.');
    var convertDataToJson = jsonDecode(response.body);
    return modelCreator.getNotificationsFromJson(convertDataToJson);
  }
}
