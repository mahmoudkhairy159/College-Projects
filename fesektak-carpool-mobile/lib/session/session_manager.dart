import 'dart:convert';
import 'package:fe_sektak/models/car.dart';
import 'package:fe_sektak/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  SharedPreferences sharedPreferences;
  User user;
  SessionManager._privateConstructor();

  static final SessionManager _instance = SessionManager._privateConstructor();

  factory SessionManager() {
    return _instance;
  }
  Future<void> getSessionManager() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  loadSession() {
    List<String> userData = sharedPreferences.getStringList('user');
    if (userData == null || userData.length != 10) {
      logout();
      return;
    }
    final rate = double.tryParse(userData[5]);
    final services = int.tryParse(userData[6]);
    final review = double.tryParse(userData[7]);
    if (rate == null || services == null || review == null) {
      logout();
      return;
    }
    List fields;
    try {
      final saved = jsonDecode(userData[8]);
      if (saved is List) fields = saved;
    } on FormatException {
      // Previous versions stored the display representation of a Dart list.
      final value = userData[8];
      if (value.startsWith('[') && value.endsWith(']')) {
        fields = value.substring(1, value.length - 1).split(', ');
      }
    }
    final hasCar = fields != null &&
        fields.length == 4 &&
        fields.every((value) => value is String) &&
        fields.first != 'null';

    user = new User(
        id: userData[0],
        nationalId: userData[1],
        name: userData[2],
        email: userData[3],
        phoneNumber: userData[4],
        rate: rate,
        numberOfServices: services,
        totalReview: review,
        car: hasCar ? Car(fields[0], fields[1], fields[2], fields[3]) : null,
        uPhoto: userData[9]);
  }

  createSession(User user) {
    this.user = user;
    sharedPreferences.setStringList('user', user.toList());
  }

  bool isLoggin() {
    return (sharedPreferences.containsKey("user"));
  }

  User getUser() {
    return user;
  }

  logout() {
    user = null;
    sharedPreferences.remove('user');
  }
}
