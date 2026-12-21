import 'dart:convert';

import 'car.dart';

class User {
  String id;
  String nationalId;
  String name;
  String email;
  String phoneNumber;
  Car? car;
  String uPhoto;
  double rate;
  int numberOfServices;
  double totalReview;
  User({
    required this.id,
    this.nationalId = '',
    this.name = '',
    this.email = '',
    this.phoneNumber = '',
    this.car,
    this.rate = 0,
    this.numberOfServices = 0,
    this.totalReview = 0,
    this.uPhoto = '',
  });

  List<String> toList() {
    return [
      id,
      nationalId,
      name,
      email,
      phoneNumber,
      rate.toString(),
      numberOfServices.toString(),
      totalReview.toString(),
      jsonEncode(car?.toList()),
      uPhoto,
    ];
  }
}
