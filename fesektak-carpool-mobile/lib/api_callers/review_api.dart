import 'dart:convert';

import 'api_caller.dart';

class ReviewApi {
  create({userData}) async {
    Map<String, dynamic> body = {
      'userId': userData['userId'].toString(),
      'rate': userData['rate'].toString(),
    };
    var response = await apiRequest('POST', 'review', body: body);
    var convertDataToJson = jsonDecode(response.body);
    return convertDataToJson['status'];
  }
}
