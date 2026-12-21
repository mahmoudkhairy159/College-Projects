import 'package:fe_sektak/factory_model_creator/error_creator.dart';
import 'package:fe_sektak/factory_model_creator/model_creator.dart';
import 'package:flutter/material.dart';

const String URL = String.fromEnvironment('API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/');

String apiTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

ModelCreator modelCreator = new ModelCreator();
ErrorCreator errorCreator = new ErrorCreator();
