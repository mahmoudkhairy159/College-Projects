import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:fe_sektak/api_callers/user_api.dart';
import 'package:fe_sektak/models/request.dart';
import 'package:fe_sektak/models/user.dart';
import 'package:fe_sektak/models/user_location.dart';
import 'package:fe_sektak/widgets/marker_options.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:fe_sektak/api_callers/api_caller.dart';
import 'package:vector_math/vector_math.dart' as math;

import 'location_poll.dart';
import '../main_screen.dart';
import '../review_screen.dart';

LatLng? driverPosition(Map data) {
  final latitude = double.tryParse(data['locationLatitude'].toString());
  final longitude = double.tryParse(data['locationLongitude'].toString());
  if (latitude == null ||
      longitude == null ||
      !latitude.isFinite ||
      !longitude.isFinite ||
      latitude.abs() > 90 ||
      longitude.abs() > 180)
    return null;
  return LatLng(latitude, longitude);
}

class MeetTimeScreen extends StatefulWidget {
  static const String id = 'RideTime_Screen';
  final Request request;

  const MeetTimeScreen({super.key, required this.request});
  @override
  _MeetTimeScreenState createState() => _MeetTimeScreenState(this.request);
}

class _MeetTimeScreenState extends State<MeetTimeScreen> {
  final Request request;
  final LocationPoll poll = LocationPoll();
  late Future<LatLng> initialPosition;
  late Future<Widget?> progress;
  late BitmapDescriptor driverIcon;
  static const locationEvent = r'App\Events\LocationsSent';
  late UserLocation userLocation;
  Set<Marker> markers = new Set();
  final pusher = PusherChannelsFlutter.getInstance();
  PusherChannel? channel;
  late String userId;
  bool inRide = false;
  _MeetTimeScreenState(this.request);

  @override
  void initState() {
    super.initState();
    userLocation = new UserLocation();
    initialPosition = locate();
    progress = waitingForDriver();
  }

  Future<LatLng> locate() async {
    await userLocation.getUserLocation();
    return userLocation.getLatLng()!;
  }

  @override
  void dispose() {
    poll.cancel();
    stopTracking();
    super.dispose();
  }

  Future<void> stopTracking() async {
    final active = channel;
    channel = null;
    if (active == null) return;
    try {
      await active.unsubscribe();
      await pusher.disconnect();
    } catch (error) {
      debugPrint('Unable to unsubscribe from ride updates: $error');
    }
  }

  Future<void> initPusher() async {
    const key = String.fromEnvironment('PUSHER_APP_KEY');
    const cluster = String.fromEnvironment(
      'PUSHER_APP_CLUSTER',
      defaultValue: 'eu',
    );
    if (key.isEmpty) throw StateError('Set PUSHER_APP_KEY to enable tracking.');
    final channelName = 'private-ride.${request.rideId}';
    await pusher.init(
      apiKey: key,
      cluster: cluster,
      useTLS: true,
      onAuthorizer: (name, socket, _) => authorizeRide(name, socket),
    );
    if (!mounted) return;
    channel = await pusher.subscribe(
      channelName: channelName,
      onEvent: (event) {
        if (event.eventName != locationEvent) return;
        if (!mounted || channel == null || inRide) return;
        if (event.data == null) return;
        dynamic data;
        try {
          data = event.data is String ? jsonDecode(event.data) : event.data;
        } on FormatException {
          return;
        }
        if (data is! Map) return;
        final position = driverPosition(data);
        if (position == null || data['currentUser'] == null) return;
        setState(() {
          userId = data['currentUser'].toString();
          markers = {
            Marker(
              markerId: MarkerId('Driver'),
              position: position,
              icon: driverIcon,
              infoWindow: InfoWindow(title: 'Driver'),
            ),
          };
        });
      },
    );
    if (!mounted) {
      await stopTracking();
      return;
    }
    await pusher.connect();
  }

  double calculateDistance(LatLng startPoint, LatLng endPoint) {
    int radius = 6371; // radius of earth in Km
    double dLat = math.radians(endPoint.latitude - startPoint.latitude);
    double dLon = math.radians(endPoint.longitude - startPoint.longitude);
    double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(math.radians(startPoint.latitude)) *
            cos(math.radians(endPoint.latitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    double c = 2 * asin(sqrt(a));
    return radius * c;
  }

  Future<Widget?> waitingForDriver() async {
    await initialPosition;
    if (!mounted) return null;
    final icon = MarkerIcon();
    await icon.createMarkerImageFromAsset();
    if (!mounted) return null;
    driverIcon = icon.getIcon();
    await initPusher();
    while (mounted &&
        (markers.isEmpty ||
            calculateDistance(
                      userLocation.getLatLng()!,
                      markers.first.position,
                    ) *
                    1000 >
                20)) {
      if (!await poll.wait(const Duration(seconds: 5)) || !mounted) return null;
      await userLocation.getUserLocation();
    }
    if (!mounted) return null;
    await stopTracking();
    if (!mounted) return null;
    UserApi apiCaller = new UserApi();
    User? user = await apiCaller.getById(userData: {'userId': userId});
    if (!mounted) return null;
    return AlertDialog(
      title: Text("Did you got him?"),
      content: Text(
        'it seems that you are ${num.parse((calculateDistance(userLocation.getLatLng()!, markers.first.position) * 1000).toStringAsFixed(2))} Meter away from the Driver.\n'
        'Car Model : ${user?.car?.carModel} \n'
        'Car Color : ${user?.car?.color} \n'
        'Car License : ${user?.car?.carLicenseId}\n'
        'Phone Number : ${user?.phoneNumber}',
      ),
      actions: [
        TextButton(
          child: Text("Press here if you saw him!"),
          onPressed: () async {
            setState(() {
              inRide = true;
              Marker marker = markers
                  .elementAt(0)
                  .copyWith(
                    iconParam: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueGreen,
                    ),
                    positionParam: new LatLng(
                      request.endPointLatitude,
                      request.endPointLongitude,
                    ),
                  );
              markers = {marker};
              progress = rideDone();
            });
          },
        ),
        TextButton(
          child: Text(
            "Press here if he didn't come!",
            style: TextStyle(color: Colors.red),
          ),
          onPressed: () {
            ///Report for spam
          },
        ),
      ],
    );
  }

  Future<Widget?> rideDone() async {
    while (mounted &&
        calculateDistance(userLocation.getLatLng()!, markers.first.position) *
                1000 >
            30) {
      if (!await poll.wait(const Duration(seconds: 5)) || !mounted) return null;
      await userLocation.getUserLocation();
    }
    if (!mounted) return null;
    return AlertDialog(
      title: Text("Thanks for using our App"),
      content: Text(
        'it seems that you are ${num.parse((calculateDistance(userLocation.getLatLng()!, markers.first.position) * 1000).toStringAsFixed(2))} Meter away from the Destination.\n',
      ),
      actions: [
        TextButton(
          child: Text("Start Review!"),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ReviewScreen(driverId: userId),
              ),
            );
          },
        ),
        TextButton(
          child: Text("No thanks", style: TextStyle(color: Colors.red)),
          onPressed: () {
            Navigator.popAndPushNamed(context, MainPage.id);
          },
        ),
      ],
    );
  }

  getAcquiringWidget() {
    return FutureBuilder<Widget?>(
      future: progress,
      builder: (BuildContext context, AsyncSnapshot<Widget?> snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.data != null) {
          return snapshot.data!;
        } else if (snapshot.error != null) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Unable to track the driver. Check location access and the tracking configuration.',
              ),
            ),
          );
        } else {
          return SizedBox();
        }
      },
    );
  }

  Widget showGoogleMap() {
    return FutureBuilder<LatLng>(
      future: initialPosition,
      builder: (BuildContext context, AsyncSnapshot<LatLng> snapshot) {
        if (snapshot.hasData) {
          return GoogleMap(
            initialCameraPosition: CameraPosition(
              target: snapshot.data!,
              zoom: 18,
            ),
            markers: markers,
            myLocationEnabled: true,
          );
        } else if (snapshot.error != null) {
          return Text(
            'Error ${snapshot.error.toString()}',
            textAlign: TextAlign.center,
          );
        } else {
          return Center(
            child: CupertinoActivityIndicator(radius: 30, animating: true),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        leading: BackButton(),
        title: Text('Ride ${request.rideId}'),
      ),
      body: Stack(
        children: <Widget>[
          Container(child: showGoogleMap()),
          Align(alignment: Alignment.center, child: getAcquiringWidget()),
        ],
      ),
    );
  }
}
