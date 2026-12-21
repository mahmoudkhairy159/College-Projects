import 'package:fe_sektak/api_callers/ride_api.dart';
import 'package:fe_sektak/session/session_manager.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:async';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fe_sektak/widgets/seat_picker.dart';
import 'package:fe_sektak/models/user_location.dart';
import 'package:fe_sektak/widgets/feedback.dart';

import '../main_screen.dart';

class RideCreation extends StatefulWidget {
  static const String id = 'RideCreation_Screen';
  @override
  _RideCreationState createState() => _RideCreationState();
}

class _RideCreationState extends State<RideCreation>
    with SingleTickerProviderStateMixin {
  late GoogleMap googleMap;
  late UserLocation userLocation;
  late TimeOfDay selectedTime;
  int currentIntValue = 4;
  RideApi apiCaller = new RideApi();
  Set<Marker> markers = <Marker>{};
  SessionManager sessionManager = new SessionManager();
  late AnimationController controller;
  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
      reverseDuration: Duration(seconds: 4),
    );
    userLocation = new UserLocation();
    selectedTime = TimeOfDay.now();
    controller.repeat();
  }

  Future<GoogleMap> getGoogleMap() async {
    Completer<GoogleMapController> _controller = Completer();
    if (userLocation.getLatLng() == null) {
      await userLocation.getUserLocation();
    }
    return googleMap = GoogleMap(
      mapType: MapType.normal,
      initialCameraPosition: CameraPosition(
        target: LatLng(
          userLocation.getLatLng()!.latitude,
          userLocation.getLatLng()!.longitude,
        ),
        zoom: 18,
      ),
      markers: markers,
      onMapCreated: (GoogleMapController controller) {
        _controller.complete(controller);
      },
      myLocationEnabled: true,
      zoomGesturesEnabled: true,
      tiltGesturesEnabled: true,
      mapToolbarEnabled: true,
    );
  }

  Widget showGoogleMap() {
    return FutureBuilder<GoogleMap>(
      future: getGoogleMap(),
      builder: (BuildContext context, AsyncSnapshot<GoogleMap> snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.data != null) {
          return googleMap;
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
        leading: BackButton(
          onPressed: () => Navigator.popAndPushNamed(context, MainPage.id),
        ),
        backgroundColor: Colors.black,
        title: Text('Ride Creation'),
        actions: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: 10, right: 10),
            child: GestureDetector(
              onTap: onButtonPressed,
              child: AnimatedIcon(
                icon: AnimatedIcons.event_add,
                progress: controller,
                size: 40,
                color: Colors.green,
              ),
            ),
          ),
        ],
      ),
      body: Stack(children: <Widget>[Container(child: showGoogleMap())]),
    );
  }

  void onButtonPressed() {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                'Declare Your Points of The Ride',
                style: TextStyle(color: Colors.white),
              ),
              Text(
                'Green for Destination',
                style: TextStyle(color: Colors.red),
              ),
              Text(
                'Red for Start Point',
                style: TextStyle(color: Colors.green),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(30)),
                  ),
                ),
                icon: Icon(Icons.flag, color: Colors.white),
                label: Text(
                  'Press Here To Show Markers',
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  addTwoMarker();
                },
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(30)),
                  ),
                ),
                label: Text(
                  'Select Time Of Ride',
                  style: TextStyle(color: Colors.white),
                ),
                icon: Icon(Icons.timer, color: Colors.white),
                onPressed: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );
                  if (mounted && t != null)
                    setState(() {
                      selectedTime = t;
                    });
                },
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(30)),
                  ),
                ),
                onPressed: () => showIntDialog(),
                child: new Text(
                  "Select Number Of Seats",
                  style: TextStyle(color: Colors.white),
                ),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(30)),
                    ),
                  ),
                  icon: Icon(Icons.arrow_forward, color: Colors.green),
                  label: Text(
                    'Create Ride !',
                    style: TextStyle(fontSize: 16, color: Colors.green),
                  ),
                  onPressed: () async {
                    if (markers.length != 2) {
                      showMessage(
                        'Select both points on the map first.',
                        context,
                      );
                      return;
                    }
                    int startIndex = 0;
                    if (markers.elementAt(0).markerId.value != 'Source') {
                      startIndex = 1;
                    }
                    final status = await apiCaller.create(
                      rideData: {
                        'startPointLatitude': markers
                            .elementAt(startIndex)
                            .position
                            .latitude,
                        'startPointLongitude': markers
                            .elementAt(startIndex)
                            .position
                            .longitude,
                        'endPointLatitude': markers
                            .elementAt(1 - startIndex)
                            .position
                            .latitude,
                        'endPointLongitude': markers
                            .elementAt(1 - startIndex)
                            .position
                            .longitude,
                        'availableSeats': currentIntValue,
                        'time': selectedTime,
                      },
                      userData: {'userId': sessionManager.getUser()!.id},
                    );
                    if (!context.mounted) return;
                    if (status == 'done') {
                      Navigator.popAndPushNamed(context, MainPage.id);
                    } else {
                      showMessage('Enter Valid data', context);
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> showIntDialog() async {
    final seats = await pickSeats(context, currentIntValue, minimum: 0);
    if (mounted && seats != null) setState(() => currentIntValue = seats);
  }

  Future<void> addTwoMarker() async {
    final int markerCount = markers.length;
    if (markerCount == 2) {
      return;
    }
    try {
      await userLocation.getUserLocation();
    } catch (_) {
      if (mounted)
        showMessage(
          'Location unavailable. Check your location permission.',
          context,
        );
      return;
    }
    if (!mounted) return;
    for (int i = 0; i < 2; i++) {
      MarkerId markerId;
      Marker marker;
      markerId = MarkerId(i == 0 ? 'Source' : 'Destination');
      marker = Marker(
        markerId: markerId,
        position: LatLng(
          userLocation.getLatLng()!.latitude,
          userLocation.getLatLng()!.longitude,
        ),
        infoWindow: InfoWindow(
          title: i == 0 ? 'Source' : 'Destination',
          snippet: '*',
        ),
        draggable: true,
        onDragEnd: (LatLng position) {
          onMarkerDragEnd(markerId, position);
        },
        icon: i == 0
            ? BitmapDescriptor.defaultMarker
            : BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      );
      setState(() {
        markers.add(marker);
      });
    }
  }

  void onMarkerDragEnd(MarkerId markerId, LatLng position) {
    if (!mounted) return;
    setState(() {
      markers = {
        for (final marker in markers)
          if (marker.markerId == markerId)
            marker.copyWith(positionParam: position)
          else
            marker,
      };
    });
  }
}
