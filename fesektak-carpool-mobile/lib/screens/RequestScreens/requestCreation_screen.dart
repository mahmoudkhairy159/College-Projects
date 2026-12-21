import 'dart:async';

import 'package:fe_sektak/api_callers/request_api.dart';
import 'package:fe_sektak/models/user_location.dart';
import 'package:fe_sektak/session/session_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fe_sektak/widgets/seat_picker.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fe_sektak/widgets/feedback.dart';

import '../main_screen.dart';

class RequestCreation extends StatefulWidget {
  static const String id = 'RequestCreation_Screen';
  @override
  _RequestCreationState createState() => _RequestCreationState();
}

class _RequestCreationState extends State<RequestCreation>
    with SingleTickerProviderStateMixin {
  late GoogleMap googleMap;
  late UserLocation userLocation;
  Set<Marker> markers = <Marker>{};
  int currentIntValue = 1;
  bool isLoaded = false;
  late TimeOfDay selectedTime;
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
    await userLocation.getUserLocation();
    return googleMap = GoogleMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(
          userLocation.getLatLng()!.latitude,
          userLocation.getLatLng()!.longitude,
        ),
        zoom: 18,
      ),
      markers: markers,
      myLocationEnabled: true,
      zoomGesturesEnabled: true,
      mapToolbarEnabled: true,
    );
  }

  Widget showGoogleMap() {
    return FutureBuilder<GoogleMap>(
      future: getGoogleMap(),
      builder: (BuildContext context, AsyncSnapshot<GoogleMap> snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.data != null) {
          isLoaded = true;
          return googleMap;
        } else if (snapshot.error != null) {
          return Text('Error! ${snapshot.error}', textAlign: TextAlign.center);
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
        backgroundColor: Colors.black,
        leading: BackButton(
          onPressed: () => Navigator.popAndPushNamed(context, MainPage.id),
        ),
        title: Text('Request Creation'),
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
              Text('Blue for Meet Point', style: TextStyle(color: Colors.blue)),
              Text(
                'Green for End Point',
                style: TextStyle(color: Colors.green),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(30)),
                  ),
                  backgroundColor: Colors.amber,
                ),
                icon: Icon(Icons.flag, color: Colors.white),
                label: Text(
                  'Press Here To Show Markers',
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  addTwoMarkers();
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
                  'Select Time Of meeting',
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
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(30)),
                  ),
                ),
                onPressed: () => showIntDialog(),
                icon: Icon(
                  Icons.airline_seat_recline_normal,
                  color: Colors.white,
                ),
                label: new Text(
                  "Select Number Of Seats you need",
                  style: TextStyle(color: Colors.white),
                ),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(30)),
                    ),
                  ),
                  icon: Icon(Icons.arrow_forward, color: Colors.white),
                  label: Text(
                    'Create Request',
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () async {
                    RequestApi apiCaller = new RequestApi();
                    if (markers.length != 2) {
                      showMessage(
                        'Select both points on the map first.',
                        context,
                      );
                      return;
                    }
                    int startIndex = 0;
                    if (markers.elementAt(0).markerId.value != 'MeetPoint') {
                      startIndex = 1;
                    }
                    final status = await apiCaller.create(
                      requestData: {
                        'meetPointLatitude': markers
                            .elementAt(startIndex)
                            .position
                            .latitude,
                        'meetPointLongitude': markers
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
                        'numberOfNeededSeats': currentIntValue,
                        'time': selectedTime,
                        'response': false,
                      },
                      userData: {'userId': sessionManager.getUser()!.id},
                    );
                    if (!context.mounted) return;
                    if (status == 'done') {
                      Navigator.popAndPushNamed(context, MainPage.id);
                    } else {
                      showMessage('Please Enter valid data', context);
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
    final seats = await pickSeats(context, currentIntValue, minimum: 1);
    if (mounted && seats != null) setState(() => currentIntValue = seats);
  }

  Future<void> addTwoMarkers() async {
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
      markerId = MarkerId(i == 0 ? 'MeetPoint' : 'Destination');
      marker = Marker(
        markerId: markerId,
        position: LatLng(
          userLocation.getLatLng()!.latitude,
          userLocation.getLatLng()!.longitude,
        ),
        infoWindow: InfoWindow(title: i == 0 ? 'MeetPoint' : 'Destination'),
        draggable: true,
        onDragEnd: (LatLng position) {
          onMarkerDragEnd(markerId, position);
        },
        icon: i == 0
            ? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue)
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
