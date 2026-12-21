import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'dart:ui' as ui;

class MarkerIcon {
  late BitmapDescriptor markerIcon;
  BitmapDescriptor getIcon() {
    return markerIcon;
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: width,
    );
    try {
      final frame = await codec.getNextFrame();
      try {
        final bytes = await frame.image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (bytes == null) throw StateError('Could not encode the map marker.');
        return bytes.buffer.asUint8List();
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  createMarkerImageFromAsset() async {
    final Uint8List loadedIcon = await getBytesFromAsset(
      'assets/images/travel-transport-hotel-vacation-holidays-tourist-tourism-travelling-traveling_54-512.png',
      100,
    );
    updateBitmap(BitmapDescriptor.bytes(loadedIcon));
  }

  void updateBitmap(BitmapDescriptor bitmap) {
    markerIcon = bitmap;
  }
}
