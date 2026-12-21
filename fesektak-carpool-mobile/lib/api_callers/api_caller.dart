import 'dart:convert';

import 'package:fe_sektak/session/session_manager.dart';
import 'package:http/http.dart' as http;
import 'package:fe_sektak/factory_model_creator/error_creator.dart';
import 'package:fe_sektak/factory_model_creator/model_creator.dart';
import 'package:material_ui/material_ui.dart';

const String URL = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8000/api/',
);

String apiTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

ModelCreator modelCreator = new ModelCreator();
ErrorCreator errorCreator = new ErrorCreator();

// Only attach the current credential to calls made to the configured API.
Future<http.Response> apiRequest(
  String method,
  String path, {
  Map? body,
  String? image,
  bool authenticated = true,
}) async {
  final uri = Uri.parse(URL + path);
  if (uri.scheme != 'https' &&
      !(uri.scheme == 'http' &&
          const ['10.0.2.2', '127.0.0.1', 'localhost'].contains(uri.host))) {
    throw StateError('Use HTTPS for remote API calls.');
  }
  final fields = <String, String>{
    if (body != null)
      for (final entry in body.entries)
        if (entry.value != null) entry.key.toString(): entry.value.toString(),
  };
  final http.BaseRequest request;
  if (image == null) {
    final form = http.Request(method, uri);
    if (body != null) form.bodyFields = fields;
    request = form;
  } else {
    request = http.MultipartRequest(method, uri)
      ..fields.addAll(fields)
      ..files.add(await http.MultipartFile.fromPath('picture', image));
  }
  final session = SessionManager();
  final token = authenticated ? session.token : null;
  request.followRedirects = false;
  request.headers['Accept'] = 'application/json';
  if (token != null) request.headers['Authorization'] = 'Bearer $token';
  final response = await request
      .send()
      .then(http.Response.fromStream)
      .timeout(const Duration(seconds: 20));
  if (response.statusCode == 401 && token != null && path != 'logout') {
    await session.expire(token);
  }
  return response;
}

Future<Map<String, dynamic>> authorizeRide(
  String channel,
  String socket,
) async {
  final response = await apiRequest(
    'POST',
    'broadcasting/auth',
    body: {'channel_name': channel, 'socket_id': socket},
  );
  if (response.statusCode != 200) throw StateError('Ride access denied.');
  return jsonDecode(response.body) as Map<String, dynamic>;
}
