import 'package:material_ui/material_ui.dart';

void showMessage(String message, BuildContext context) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
