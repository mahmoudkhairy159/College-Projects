import 'package:material_ui/material_ui.dart';

Future<int?> pickSeats(
  BuildContext context,
  int current, {
  required int minimum,
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Number of seats'),
      children: [
        for (int count = minimum; count <= 4; count++)
          ListTile(
            title: Text('$count'),
            selected: count == current,
            trailing: count == current ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, count),
          ),
      ],
    ),
  );
}
