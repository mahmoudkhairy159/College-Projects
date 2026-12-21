import 'package:fe_sektak/api_callers/request_api.dart';
import 'package:fe_sektak/models/request.dart';
import 'package:fe_sektak/session/session_manager.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:async';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:fe_sektak/widgets/seat_picker.dart';
import 'package:fe_sektak/models/user_location.dart';
import 'package:fe_sektak/widgets/feedback.dart';

import '../main_screen.dart';
import 'requests_screen.dart';

class RequestUpdateScreen extends StatefulWidget {
  static const String id = 'UpdateRide_Screen';
  final Request request;
  const RequestUpdateScreen({Key? key, required this.request})
    : super(key: key);
  @override
  _RequestUpdateState createState() => _RequestUpdateState(this.request);
}

class _RequestUpdateState extends State<RequestUpdateScreen>
    with SingleTickerProviderStateMixin {
  late GoogleMap googleMap;
  late UserLocation userLocation;
  late TimeOfDay selectedTime;
  late int currentIntValue;
  final Request request;
  RequestApi apiCaller = new RequestApi();
  Set<Marker> markers = <Marker>{};
  SessionManager sessionManager = new SessionManager();
  late bool available;
  late AnimationController controller;

  _RequestUpdateState(this.request);
  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
      reverseDuration: Duration(seconds: 4),
    );
    currentIntValue = request.numberOfNeededSeats;
    userLocation = new UserLocation();
    selectedTime = request.meetPoint.meetingTime;
    controller.repeat();
    initMarkers();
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
          onPressed: () => Navigator.popAndPushNamed(context, RequestScreen.id),
        ),
        backgroundColor: Colors.black,
        title: Text('Update Request'),
        actions: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: 10, right: 10),
            child: GestureDetector(
              onTap: onButtonPressed,
              child: AnimatedIcon(
                icon: AnimatedIcons.arrow_menu,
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
              Text('Note that', style: TextStyle(color: Colors.white)),
              Text('Blue for Meet point', style: TextStyle(color: Colors.red)),
              Text(
                'Green for Destination',
                style: TextStyle(color: Colors.green),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(30)),
                  ),
                ),
                label: Text(
                  'Update Time Of Ride',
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
                  "Update Number Of Seats",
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
                  icon: Icon(Icons.arrow_forward, color: Colors.blue),
                  label: Text(
                    'Update Request',
                    style: TextStyle(fontSize: 16, color: Colors.blue),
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
                    if (markers.elementAt(0).markerId.value != 'MeetPoint') {
                      startIndex = 1;
                    }
                    final status = await apiCaller.update(
                      requestData: {
                        'requestId': request.requestId,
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
                      },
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
    final seats = await pickSeats(context, currentIntValue, minimum: 1);
    if (mounted && seats != null) setState(() => currentIntValue = seats);
  }

  void initMarkers() {
    final int markerCount = markers.length;
    if (markerCount == 2) {
      return;
    }
    for (int i = 0; i < 2; i++) {
      MarkerId markerId;
      Marker marker;
      markerId = MarkerId(i == 0 ? 'MeetPoint' : 'Destination');
      marker = Marker(
        markerId: markerId,
        position: i == 0
            ? LatLng(request.meetPoint.latitude, request.meetPoint.longitude)
            : LatLng(request.endPointLatitude, request.endPointLongitude),
        infoWindow: InfoWindow(
          title: i == 0 ? 'MeetPoint' : 'Destination',
          snippet: '*',
        ),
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
