import 'package:material_ui/material_ui.dart';
import 'package:fe_sektak/screens/home_screen.dart';
import 'package:fe_sektak/screens/RequestScreens/requests_screen.dart';
import 'package:fe_sektak/screens/RideScreens/rides_screen.dart';

class MainPage extends StatefulWidget {
  static const String id = 'Main_Page';

  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage>
    with SingleTickerProviderStateMixin {
  List<Widget> screens = [RideScreen(), HomeScreen(), RequestScreen()];
  late TabController controller;

  @override
  void initState() {
    super.initState();
    controller = TabController(
      length: screens.length,
      vsync: this,
      initialIndex: index,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  int index = 1;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[index],
      bottomNavigationBar: TabBar(
        labelColor: Colors.amber,
        unselectedLabelColor: Colors.black.withValues(alpha: 0.4),
        tabs: [
          Tab(
            icon: Icon(
              Icons.directions_car,
              color: index == 0 ? Colors.amber : Colors.black,
            ),
            text: 'Rides',
          ),
          Tab(
            icon: Icon(
              Icons.home,
              color: index == 1 ? Colors.amber : Colors.black,
            ),
            text: 'Home',
          ),
          Tab(
            icon: Icon(
              Icons.label,
              color: index == 2 ? Colors.amber : Colors.black,
            ),
            text: 'Requests',
          ),
        ],
        onTap: (value) {
          setState(() {
            index = value;
          });
        },
        controller: controller,
      ),
    );
  }
}
