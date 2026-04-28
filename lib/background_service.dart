import 'dart:async';
import 'dart:developer';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:zocar_driver/firebase_options.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/model/driver_location_update.dart';

Future<void> initializeBackgroundService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      isForegroundMode: true,
      notificationChannelId: 'zocar_location_channel',
      initialNotificationTitle: 'ZoCar Driver',
      initialNotificationContent: 'Location service running...',
      foregroundServiceNotificationId: 888,
      foregroundServiceTypes: [AndroidForegroundType.location],
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onStart,
      onBackground: onIosBackground,
    ),
  );
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
    service.setForegroundNotificationInfo(
      title: "ZoCar Driver",
      content: "Starting location tracking...",
    );
  }

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  service.on('setDriverId').listen((event) async {
    final int driverId = event?['driverId'] ?? 0;

    if (driverId == 0) {
      log("❌ BG: driverId is 0, aborting");
      return;
    }

    log("✅ BG: driverId=$driverId, starting geolocator stream");

    // ✅ Use geolocator — works in background isolates
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      log("❌ BG: Location service disabled");
      print("❌ BG: Location service disabled");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      log("❌ BG: Location permission denied ($permission)");
      return;
    }

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // meters
    );

    DateTime? lastSentAt;
    const int throttleSeconds = 5;

    Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((Position position) async {
      // Throttle
      final now = DateTime.now();
      if (lastSentAt != null &&
          now.difference(lastSentAt!).inSeconds < throttleSeconds) {
        return;
      }
      lastSentAt = now;

      final lat = position.latitude;
      final lng = position.longitude;

      log("📍 BG LOCATION [$driverId]: $lat, $lng");

      if (service is AndroidServiceInstance) {
        service.setForegroundNotificationInfo(
          title: "ZoCar Driver — Active",
          content: "Tracking your location in background",
          // content: "Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}",
        );
      }

      try {
        final update = DriverLocationModel(
          rotation: position.heading,
          active: true,
          driverId: driverId,
          driverLatitude: lat,
          driverLongitude: lng,
        );

        await Constant.driverLocationUpdate
            .doc(driverId.toString())
            .set(update.toJson(), SetOptions(merge: true));

        log("✅ BG Firestore updated for driver $driverId");
        print("✅ BG Firestore updated for driver $driverId");
      } catch (e) {
        log("❌ BG Firestore error: $e");
        print("❌ BG Firestore error: $e");
      }
    }, onError: (e) {
      log("❌ BG geolocator stream error: $e");
      print("❌ BG geolocator stream error: $e");
    });
  });
}