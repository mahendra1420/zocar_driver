import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart' as geo;
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/helpers/devlog.dart';
import 'package:zocar_driver/model/driver_location_update.dart';
import 'package:zocar_driver/model/user_model.dart';
import 'package:zocar_driver/service/api.dart';
import 'package:zocar_driver/utils/preferences.dart';

import '../model/Image_model.dart';
import '../model/payment_setting_model.dart';

const int LOCATION_UPDATE_INTERVAL_SECONDS = 5;

class MainPageController extends GetxController {
  Location location = Location();
  StreamSubscription<LocationData>? locationSubscription;
  List<ImageModelData> imageList = [];
  List<ImageModelData> imageListHeader = [];
  List<ImageModelData> imageListFooter = [];

  DateTime? _lastLocationSentAt;

  @override
  void onInit() {
    getUsrData();
    getCurrentLocation();
    updateToken();
    updateCurrentLocation(bypass: true);
    getPaymentSettingData();
    // getBanner();
    super.onInit();
  }

  Future<void> handleLocationPermission() async {
    // Check if location service is enabled
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }

    PermissionStatus permissionStatus = await location.hasPermission();

    if (permissionStatus == PermissionStatus.denied) {
      permissionStatus = await location.requestPermission();
    }

    if (permissionStatus == PermissionStatus.granted) {
      _startLocationUpdates();
    } else if (permissionStatus == PermissionStatus.deniedForever) {
      _showSettingsDialog();
    } else {
      _showPermissionDialog();
    }
  }

  Future<void> updateCurrentLocation({bool bypass = false}) async {
    if (isActive.value || bypass) {
      await handleLocationPermission();
      await startKillModeLocationService(); // ← ADD THIS
    } else {
      stopKillModeLocationService(); // ← ADD THIS

      DriverLocationModel driverLocationUpdate = DriverLocationModel(
        rotation: 0,
        active: false,
        driverId: Preferences.getInt(Preferences.userId),
        driverLatitude: 0,
        driverLongitude: 0,
      );

      Constant.driverLocationUpdate
          .doc(driverLocationUpdate.driverId?.toString())
          .set(driverLocationUpdate.toJson());
    }
  }
  void _startLocationUpdates() async {
    try {
      await location.enableBackgroundMode(enable: true);
    } on PlatformException catch (e) {
      devlogError("flkjglksdjlskdjflkdsfjsdkl :${e.message}");
      Future.delayed(Duration(seconds: 3), () {
        if (e.message?.startsWith("Background location permission denied") ?? false) {
          showBackgroundPermissionDeniedDialog();
        }
      });
    } catch (e) {
      devlogError("fjdsfjs;jfs df $e");
    }
    location.changeSettings(accuracy: LocationAccuracy.high, distanceFilter: double.parse(Constant.driverLocationUpdateUnit.toString()));
    // try {
    //   devlog("Location CANCELLING", name: "[LOCATION]");
    //   await locationSubscription.cancel();
    //   devlog("Location CANCELLED", name: "[LOCATION]");
    // } catch (e) {
    //   devlog("Location CANCELATION ERROR", name: "[LOCATION]");
    //   devlogError("dfsjdlfjsdlfsdhfsd");
    // }
    // locationSubscription = location.onLocationChanged.listen((locationData) {
    //   LocationData currentLocation = locationData;
    //   Constant.currentLocation = locationData;
    //   DriverLocationUpdate driverLocationUpdate = DriverLocationUpdate(
    //       rotation: currentLocation.heading.toString(),
    //       active: isActive.value,
    //       driverId: Preferences.getInt(Preferences.userId).toString(),
    //       driverLatitude: currentLocation.latitude.toString(),
    //       driverLongitude: currentLocation.longitude.toString()
    //   );
    //   Constant.driverLocationUpdate.doc(Preferences.getInt(Preferences.userId).toString()).set(driverLocationUpdate.toJson());
    //   setCurrentLocation(currentLocation.latitude.toString(), currentLocation.longitude.toString());
    // });
    devlog("Location EVENT STREAM STARTED", name: "[LOCATION]");
    location.getLocation().then((value) {
      updateLocationee(value);
    });
    locationSubscription ??= location.onLocationChanged.listen(
      (LocationData locationData) {
        devlog("Location event received", name: "[LOCATION]");

        // Null safety check
        if (locationData.latitude == null || locationData.longitude == null) {
          devlog("Skipped: latitude or longitude is null", name: "[LOCATION]");
          return;
        }

        final now = DateTime.now();

        // Throttle check
        if (_lastLocationSentAt != null) {
          final diffSeconds = now.difference(_lastLocationSentAt!).inSeconds;

          devlog("Time since last send: $diffSeconds seconds", name: "[LOCATION]");

          if (diffSeconds < LOCATION_UPDATE_INTERVAL_SECONDS) {
            devlog("Skipped: throttle active (< $LOCATION_UPDATE_INTERVAL_SECONDS sec)", name: "[LOCATION]");
            return;
          }
        }

        _lastLocationSentAt = now;

        final driverId = Preferences.getInt(Preferences.userId);

        devlog("Sending location update", name: "[LOCATION]");

        devlog(
            "Lat: ${locationData.latitude}, "
            "Lng: ${locationData.longitude}, "
            "Heading: ${locationData.heading}",
            name: "[LOCATION]");

        final update = DriverLocationModel(
          rotation: (locationData.heading ?? 0),
          active: isActive.value,
          driverId: driverId,
          driverLatitude: locationData.latitude!,
          driverLongitude: locationData.longitude!,
        );

        Constant.driverLocationUpdate.doc(driverId.toString()).set(update.toJson(), SetOptions(merge: true)).then((_) {
          devlog("Firestore update SUCCESS", name: "[LOCATION]");
        }).catchError((error) {
          devlogError("Firestore update FAILED: $error");
        });

        setCurrentLocation(
          locationData.latitude!.toString(),
          locationData.longitude!.toString(),
        );

        devlog("Local state updated", name: "[LOCATION]");
      },
      onError: (e) {
        devlogError("Location stream error: $e");
      },
    );
  }

  updateLocationee(LocationData locationData) {
    devlog("Location event received", name: "[LOCATION]");

    // Null safety check
    if (locationData.latitude == null || locationData.longitude == null) {
      devlog("Skipped: latitude or longitude is null", name: "[LOCATION]");
      return;
    }

    final now = DateTime.now();

    // Throttle check
    if (_lastLocationSentAt != null) {
      final diffSeconds = now.difference(_lastLocationSentAt!).inSeconds;

      devlog("Time since last send: $diffSeconds seconds", name: "[LOCATION]");

      if (diffSeconds < LOCATION_UPDATE_INTERVAL_SECONDS) {
        devlog("Skipped: throttle active (< $LOCATION_UPDATE_INTERVAL_SECONDS sec)", name: "[LOCATION]");
        return;
      }
    }

    _lastLocationSentAt = now;

    final driverId = Preferences.getInt(Preferences.userId);

    devlog("Sending location update", name: "[LOCATION]");

    devlog(
        "Lat: ${locationData.latitude}, "
        "Lng: ${locationData.longitude}, "
        "Heading: ${locationData.heading}",
        name: "[LOCATION]");

    final update = DriverLocationModel(
      rotation: (locationData.heading ?? 0),
      active: isActive.value,
      driverId: driverId,
      driverLatitude: locationData.latitude!,
      driverLongitude: locationData.longitude!,
    );

    Constant.driverLocationUpdate.doc(driverId.toString()).set(update.toJson(), SetOptions(merge: true)).then((_) {
      devlog("Firestore update SUCCESS", name: "[LOCATION]");
    }).catchError((error) {
      devlogError("Firestore update FAILED: $error");
    });

    setCurrentLocation(
      locationData.latitude!.toString(),
      locationData.longitude!.toString(),
    );

    devlog("Local state updated", name: "[LOCATION]");
  }

  void _showPermissionDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Location Access Required'),
        content: const Text(
          'Location permission is required to update your live position. Please allow access.',
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await handleLocationPermission();
            },
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void showBackgroundPermissionDeniedDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Background Location Required'),
        content: const Text(
          'Background location access is permanently denied.\n\n'
          'To keep updating your live location while the app is closed, '
          'please select "Allow all the time" location access from App Settings.',
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              geo.Geolocator.openAppSettings();
            },
            child: const Text('OPEN SETTINGS'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void _showSettingsDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'Location permission is permanently denied. Please enable it from app settings.',
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              geo.Geolocator.openAppSettings();
            },
            child: const Text('OPEN SETTINGS'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<dynamic> getBanner() async {
    try {
      final response = await http.get(Uri.parse(API.getBannerAdvertisement), headers: API.header);
      log("getBanner Details:  ${response.body}");
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200 && responseBody['success'] == "success") {
        ImageModel model = ImageModel.fromJson(responseBody);
        imageList = model.data!;
        for (int i = 0; i < imageList.length; i++) {
          if (imageList[i].banner_type == "header") {
            imageListHeader.add(imageList[i]);
          } else {
            imageListFooter.add(imageList[i]);
          }
        }
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
      } else {
        ShowToastDialog.showToast('Something want wrong. Please try again later');
        throw Exception('Failed to load album');
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
    }
    return null;
  }

  updateToken() async {
    try {
      // use the returned token to send messages to users from your custom server
      String? token = await FirebaseMessaging.instance.getToken();
      devlog("getToken updateToken ==> ${token}");
      if (token != null) {
        updateFCMToken(token);
      }
    } catch(e){
      devlogError("error in update firebase token in main page contoller");
    }
  }

  Future<void> getCurrentLocation() async {
    final Location locationService = Location();

    try {
      /// 1️⃣ Check service enabled
      bool serviceEnabled = await locationService.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await locationService.requestService();
        if (!serviceEnabled) {
          devlogError("Location service disabled");
          return;
        }
      }

      /// 2️⃣ Check permission
      PermissionStatus permission = await locationService.hasPermission();

      if (permission == PermissionStatus.denied) {
        permission = await locationService.requestPermission();
        if (permission != PermissionStatus.granted) {
          devlogError("Location permission denied");
          return;
        }
      }

      /// 3️⃣ Handle permanently denied
      if (permission == PermissionStatus.deniedForever) {
        devlogError("Location permission denied forever");
        ShowToastDialog.showToast("Location permission denied forever. Please open settings and enable location permission for ZoCar app.!");
        // await openAppSettings(); // from permission_handler
        return;
      }

      /// 4️⃣ Safe to fetch location
      LocationData location = await locationService.getLocation();

      if (location.latitude == null || location.longitude == null) {
        devlogError("Location is null");
        return;
      }

      /// 5️⃣ Reverse geocoding
      List<geocoding.Placemark> placeMarks = await geocoding.placemarkFromCoordinates(
        location.latitude!,
        location.longitude!,
      );

      Constant.taxList.clear();

      for (var tax in Constant.allTaxList) {
        if (placeMarks.isNotEmpty && placeMarks.first.country?.toUpperCase() == tax.country?.toUpperCase()) {
          Constant.taxList.add(tax);
        }
      }

      devlog("Tax list count: ${Constant.taxList.length}");

      setCurrentLocation(
        location.latitude!.toString(),
        location.longitude!.toString(),
      );
    } catch (e, s) {
      devlogError("Error in getCurrentLocation: $e");
    }
  }

  // getDrawerItem() {
  //   drawerItems = [
  //
  //   ];
  // }

  Rx<UserModel> userModel = UserModel().obs;

  Future<bool> getUsrData() async {
    try {
      userModel.value = Constant.getUserData();
      // getDrawerItem();
      Map<String, String> bodyParams = {
        'phone': userModel.value.userData!.phone.toString(),
        'user_cat': "driver",
      };
      final responsePhone = await http.post(Uri.parse(API.getProfileByPhone), headers: API.header, body: jsonEncode(bodyParams));
      Map<String, dynamic> responseBodyPhone = json.safeDecode(responsePhone.body);
      if (responsePhone.statusCode == 200 && responseBodyPhone['success'] == "success") {
        // ShowToastDialog.closeLoader();
        UserModel? value = UserModel.fromJson(responseBodyPhone);
        Preferences.setString(Preferences.user, jsonEncode(value));
        userModel.value = value;
        isActive.value = userModel.value.userData!.online == "yes" ? true : false;
        await updateCurrentLocation();
        return true;
      } else {
        isActive.value = false;
        ShowToastDialog.showToast(responseBodyPhone['error']?.toString());
        return false;
      }
    } catch (e) {
      devlogError("dfjshlkhfethek");
      return false;
    }
  }

  RxBool isActive = false.obs;
  RxInt selectedDrawerIndex = 0.obs;

  // var drawerItems = [];

  // onSelectItem(int index) {
  //   devlog("Selected Drawer Index: $index");
  //   if (userModel.value.userData!.parcelDelivery.toString() != "yes" || Constant.parcelActive != "yes") {
  //     devlog("Selected Drawer Index in if: $index");
  //     if (index == 11) {
  //       return showLogoutDialog();
  //     } else {
  //       devlog("Selected Drawer Index in if inner: $index");
  //       selectedDrawerIndex.value = index;
  //     }
  //   } else {
  //     devlog("Selected Drawer Index in else: $index");
  //     if (index == 13) {
  //       return showLogoutDialog();
  //     } else {
  //       devlog("Selected Drawer Index in else inner: $index");
  //       selectedDrawerIndex.value = index;
  //     }
  //   }
  //   devlog("Selected Drawer Index at last: $index && selectedDrawerIndex: ${selectedDrawerIndex.value}");
  //   getDrawerItem();
  //   Get.back();
  // }

  // void showLogoutDialog() {
  //   Get.dialog(
  //     AlertDialog(
  //       title: Text('Logout'),
  //       content: Text('Are you sure you want to Sign out?'),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(),
  //           child: Text('No'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Preferences.clearKeyData(Preferences.isLogin);
  //             Preferences.clearKeyData(Preferences.user);
  //             Preferences.clearKeyData(Preferences.userId);
  //             Get.offAll(LoginScreen());
  //           },
  //           child: Text('Yes'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

/*  updateCurrentLocation() async {
    if (isActive.value) {
      PermissionStatus permissionStatus = await location.hasPermission();
      if (permissionStatus == PermissionStatus.granted) {
        location.enableBackgroundMode(enable: true);
        location.changeSettings(accuracy: LocationAccuracy.high, distanceFilter: double.parse(Constant.driverLocationUpdateUnit.toString()));
        locationSubscription = location.onLocationChanged.listen((locationData) {
          LocationData currentLocation = locationData;
          Constant.currentLocation = locationData;
          DriverLocationUpdate driverLocationUpdate = DriverLocationUpdate(
              rotation: currentLocation.heading.toString(),
              active: isActive.value,
              driverId: Preferences.getInt(Preferences.userId).toString(),
              driverLatitude: currentLocation.latitude.toString(),
              driverLongitude: currentLocation.longitude.toString());
          Constant.driverLocationUpdate.doc(Preferences.getInt(Preferences.userId).toString()).set(driverLocationUpdate.toJson());
          setCurrentLocation(currentLocation.latitude.toString(), currentLocation.longitude.toString());
        });
      } else {
        location.requestPermission().then((permissionStatus) {
          if (permissionStatus == PermissionStatus.granted) {
            location.enableBackgroundMode(enable: true);
            location.changeSettings(accuracy: LocationAccuracy.high, distanceFilter: double.parse(Constant.driverLocationUpdateUnit.toString()));
            locationSubscription = location.onLocationChanged.listen((locationData) {
              LocationData currentLocation = locationData;
              Constant.currentLocation = locationData;
              DriverLocationUpdate driverLocationUpdate = DriverLocationUpdate(
                  rotation: currentLocation.heading.toString(),
                  active: isActive.value,
                  driverId: Preferences.getInt(Preferences.userId).toString(),
                  driverLatitude: currentLocation.latitude.toString(),
                  driverLongitude: currentLocation.longitude.toString());
              Constant.driverLocationUpdate.doc(Preferences.getInt(Preferences.userId).toString()).set(driverLocationUpdate.toJson());
              setCurrentLocation(currentLocation.latitude.toString(), currentLocation.longitude.toString());
            });
          }
        });
      }
    } else {
      DriverLocationUpdate driverLocationUpdate =
      DriverLocationUpdate(rotation: "0", active: false, driverId: Preferences.getInt(Preferences.userId).toString(), driverLatitude: "0", driverLongitude: "0");
      Constant.driverLocationUpdate.doc(Preferences.getInt(Preferences.userId).toString()).set(driverLocationUpdate.toJson());
    }
  }*/

  // deleteCurrentOrderLocation() {
//   RideData? rideData = Constant.getCurrentRideData();
//   if (rideData != null) {
//     String orderId = "";
//     if (rideData.rideType! == 'driver') {
//       orderId = '${rideData.idUserApp}-${rideData.id}-${rideData.idConducteur}';
//     } else {
//       orderId = (double.parse(rideData.idUserApp.toString()) < double.parse(rideData.idConducteur!))
//           ? '${rideData.idUserApp}-${rideData.id}-${rideData.idConducteur}'
//           : '${rideData.idConducteur}-${rideData.id}-${rideData.idUserApp}';
//     }
//     Location location = Location();
//     location.enableBackgroundMode(enable: false);
//     Constant.locationUpdate.doc(orderId).delete().then((value) async {
//       await updateCurrentLocation(data: rideData);
//       Preferences.clearKeyData(Preferences.currentRideData);
//       locationSubscription.cancel();
//     });
//   }
// }

  // getDrawerItemWidget(int pos) {
  //   if (Constant.parcelActive == "yes" && userModel.value.userData!.parcelDelivery.toString() == "yes") {
  //     switch (pos) {
  //       case 0:
  //         return AllRidesScreen();
  //       case 1:
  //         return SearchParcelScreen();
  //       case 2:
  //         return const AllParcelScreen();
  //       case 3:
  //         return DocumentStatusScreen();
  //       case 4:
  //         return VehicleInfoScreen();
  //       case 5:
  //         return MyProfileScreen();
  //       case 6:
  //         return const CarServiceBookHistory();
  //       case 7:
  //         return WalletScreen();
  //       case 8:
  //         return const ShowBankDetails();
  //       /*case 9:
  //         return const LocalizationScreens(intentType: "dashBoard");*/
  //       case 9:
  //         return const ContactUsScreen();
  //       case 10:
  //         return const TermsOfServiceScreen();
  //       case 11:
  //         return const PrivacyPolicyScreen();
  //       case 12:
  //         return HowToUse();
  //       default:
  //         return Text("Error".toString());
  //     }
  //   } else {
  //     switch (pos) {
  //       case 0:
  //         return AllRidesScreen();
  //       case 1:
  //         return DocumentStatusScreen();
  //       case 2:
  //         return VehicleInfoScreen();
  //       case 3:
  //         return MyProfileScreen();
  //       case 4:
  //         return const CarServiceBookHistory();
  //       case 5:
  //         return WalletScreen();
  //       case 6:
  //         return const ShowBankDetails();
  //       /*case 7:
  //         return const LocalizationScreens(intentType: "dashBoard");*/
  //       case 7:
  //         return const ContactUsScreen();
  //       case 8:
  //         return const TermsOfServiceScreen();
  //       case 9:
  //         return const PrivacyPolicyScreen();
  //       case 10:
  //         return HowToUse();
  //       default:
  //         return Text("Error".toString());
  //     }
  //   }
  // }

  Future<dynamic> setCurrentLocation(String latitude, String longitude) async {
    try {
      Map<String, dynamic> bodyParams = {
        'id_user': Preferences.getInt(Preferences.userId),
        'user_cat': userModel.value.userData!.userCat,
        'latitude': latitude,
        'longitude': longitude
      };
      final response = await http.post(Uri.parse(API.updateLocation), headers: API.header, body: jsonEncode(bodyParams));
      Map<String, dynamic> responseBody = {};
      try {
        responseBody = json.safeDecode(response.body);
        devlog("update location-->${responseBody}");
      } catch (e) {
        devlogError("alkflahrieuhr $e");
      }
      if (response.statusCode == 200) {
        return responseBody;
      }
    } catch (e) {
      ShowToastDialog.showToast(e.toString());
    }
    return null;
  }

  Future<dynamic> updateFCMToken(String token) async {
    try {
      Map<String, dynamic> bodyParams = {'user_id': Preferences.getInt(Preferences.userId), 'fcm_id': token, 'device_id': "", 'user_cat': userModel.value.userData!.userCat};
      final response = await http.post(Uri.parse(API.updateToken), headers: API.header, body: jsonEncode(bodyParams));

      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200) {
        return responseBody;
      } else {}
    } on TimeoutException catch (e) {
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      ShowToastDialog.showToast(e.toString());
    } catch (e) {
      ShowToastDialog.showToast(e.toString());
    }
    return null;
  }

  Future<dynamic> changeOnlineStatus(bodyParams) async {
    try {
      // ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.changeStatus), headers: API.header, body: jsonEncode(bodyParams));

      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200) {
        ShowToastDialog.closeLoader();
        updateCurrentLocation();
        return responseBody;
      } else {
        // ShowToastDialog.closeLoader();
      }
    } on TimeoutException catch (e) {
      // ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      // ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      // ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    } catch (e) {
      // ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    }
    return null;
  }

  Future<dynamic> getPaymentSettingData() async {
    try {
      final response = await http.get(Uri.parse(API.paymentSetting), headers: API.header);

      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200 && responseBody['success'] == "success") {
        Preferences.setString(Preferences.paymentSetting, jsonEncode(responseBody));
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
      } else {}
    } on TimeoutException catch (e) {
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      ShowToastDialog.showToast(e.toString());
    } catch (e) {
      // ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    }
    return null;
  }


  static PaymentSettingModel getPaymentSetting() {
    final String user = Preferences.getString(Preferences.paymentSetting);
    if (user.isNotEmpty) {
      Map<String, dynamic> userMap = jsonDecode(user);
      return PaymentSettingModel.fromJson(userMap);
    }
    return PaymentSettingModel();
  }



// Call this when driver goes ONLINE
  Future<void> startKillModeLocationService() async {
    final service = FlutterBackgroundService();
    final isRunning = await service.isRunning();

    if (!isRunning) {
      await service.startService();

      // ✅ Give the isolate time to boot before sending the event
      await Future.delayed(const Duration(seconds: 2));
    }

    service.invoke('setDriverId', {
      'driverId': Preferences.getInt(Preferences.userId),
    });

    devlog("Kill mode location service STARTED", name: "[BACKGROUND]");
    log("Kill mode location service STARTED", name: "[BACKGROUND]");
  }
// Call this when driver goes OFFLINE
  Future<void> stopKillModeLocationService() async {
    final service = FlutterBackgroundService();
    final isRunning = await service.isRunning();

    if (isRunning) {
      service.invoke('stopService');
      devlog("Kill mode location service STOPPED", name: "[BACKGROUND]");
      log("Kill mode location service STOPPED", name: "[BACKGROUND]");
    }
  }

}
