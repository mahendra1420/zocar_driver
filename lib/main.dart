// ignore_for_file: empty_catches, must_be_immutable, unused_local_variable, deprecated_member_use

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:zocar_driver/controller/main_page_controller.dart';
import 'package:zocar_driver/controller/settings_controller.dart';
import 'package:zocar_driver/firebase_options.dart';
import 'package:zocar_driver/helpers/size_ext.dart';
import 'package:zocar_driver/page/auth_screens/login_screen.dart';
import 'package:zocar_driver/page/auth_screens/mobile_number_screen.dart';
import 'package:zocar_driver/page/main_page.dart';
import 'package:zocar_driver/service/api.dart';
import 'package:zocar_driver/themes/button_them.dart';
import 'package:zocar_driver/themes/custom_alert_dialog.dart';
import 'package:zocar_driver/themes/custom_dialog_box.dart';

import 'background_service.dart';
import 'constant/constant.dart';
import 'constant/show_toast_dialog.dart';
import 'controller/all_rides_controller.dart';
import 'helpers/devlog.dart';
import 'helpers/upgrader/app_upgrader.dart';
import 'model/user_model.dart';
import 'page/chats_screen/conversation_screen.dart';
import 'service/localization_service.dart';
import 'themes/constant_colors.dart';
import 'utils/preferences.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  log("MyNotificationStatus firebaseMessagingBackgroundHandler data ==> ${message.data}");
  log("MyNotificationStatus firebaseMessagingBackgroundHandler notification ==> ${message.notification?.toString()}");

  log("_firebaseMessagingBackgroundHandler");
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    if (message.notification == null) showNoti(message, true);
  } catch (e, stackTrace) {
    print('Error in _firebaseMessagingBackgroundHandler: $e');
    print('Stack Trace: $stackTrace');
  }
}

final flutterNotiPlugin = FlutterLocalNotificationsPlugin();

void cancelRepeatingNotification() {
  flutterNotiPlugin.cancelAll();
}


void logFullNotification(RemoteMessage message) {
  print("🔔🔔🔔 FULL NOTIFICATION START 🔔🔔🔔");

  // Convert everything into a Map
  final fullData = {
    "data": message.data,
    "notification": {
      "title": message.notification?.title,
      "body": message.notification?.body,
    },
    "android": {
      "channelId": message.notification?.android?.channelId,
      "clickAction": message.notification?.android?.clickAction,
      "imageUrl": message.notification?.android?.imageUrl,
      "smallIcon": message.notification?.android?.smallIcon,
    },
    "apple": {
      "subtitle": message.notification?.apple?.subtitle,
      "badge": message.notification?.apple?.badge,
      "sound": message.notification?.apple?.sound?.name,
    },
    "messageId": message.messageId,
    "sentTime": message.sentTime?.toString(),
    "from": message.from,
    "category": message.category,
    "collapseKey": message.collapseKey,
    "ttl": message.ttl,
  };

  print("📦 FULL MAP: $fullData");

  print("🔔🔔🔔 FULL NOTIFICATION END 🔔🔔🔔");
}


showNoti(RemoteMessage message, bool isInBackgournd) {
  logFullNotification(message);
  if ((message.data['title'] ?? message.notification?.title) != null) {
    int id = stableIntHash(message.data['title'] ?? message.notification?.title ?? "-");
    String? title = message.data['title'] ?? message.notification?.title ?? 'Default Title';
    String? body = message.data['body'] ?? message.notification?.body ?? 'Default Body';
    String status = message.data['status']?.toString().toLowerCase() ?? "";

    log("MyNotification title ==> $title");
    log("MyNotification body ==> $body");
    log("MyNotification status ==> $status");
    log("MyNotification isInBackgournd ==> $isInBackgournd");

    String soundName = 'default_sound';
    if (status == "new") {
      soundName = 'order_received';
    } else {
      soundName = 'ipl_horn';
    }
    log("MyNotification sound ==> $soundName");

    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      status == "new" ? 'high_importance_channel' : 'high_importance_channel2',
      status == "new" ? 'High Importance Notifications' : 'Other Notifications',
      channelDescription: 'Channel for app notifications',
      importance: status == "new" ? Importance.high : Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      autoCancel: true,
      sound: RawResourceAndroidNotificationSound(soundName),
    );

    flutterNotiPlugin.show(
      id,
      title,
      body,
      NotificationDetails(android: androidDetails),
      payload: json.encode(message.data),
    );
  }
}

void display(RemoteMessage message) async {
  try {
    log("MyNotificationStatus message ==> ${message.data['sound']}");
    logFullNotification(message);
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    String? sound = message.data['sound'];
    NotificationDetails notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
      "01",
      "high_importance_channel",
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound(sound ?? 'ipl_horn'),
    ));

    await flutterNotiPlugin.show(
      id,
      message.notification!.title,
      message.notification!.body,
      notificationDetails,
      payload: jsonEncode(message.data),
    );
  } on Exception {}
}

int stableIntHash(String input) {
  int hash = 0;
  for (int i = 0; i < input.length; i++) {
    hash = (hash * 31 + input.codeUnitAt(i)) & 0x7FFFFFFF;
  }
  return hash;
}

PackageInfo? packageInfo;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  await Preferences.initPref();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await _setupFirebaseCrashlytics();
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  var request = await FirebaseMessaging.instance.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );
  // ✅ Create notification channel FIRST
  await _createNotificationChannel();

  await initializeBackgroundService();

  if (!Platform.isIOS) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    if (androidInfo.version.sdkInt > 28) {
      AndroidGoogleMapsFlutter.useAndroidViewSurface = true;
    }
  }

  packageInfo = await PackageInfo.fromPlatform();

  runApp(MyApp());
}
Future<void> _createNotificationChannel() async {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // ✅ Initialize first
  const AndroidInitializationSettings androidSettings =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initSettings =
  InitializationSettings(android: androidSettings);

  await flutterLocalNotificationsPlugin.initialize(initSettings);

  // ✅ Then create channel
  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'zocar_location_channel',
    'ZoCar Location Service',
    description: 'Used for background location tracking',
    importance: Importance.low,
  );

  final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
  flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  // ✅ Null check before calling
  if (androidPlugin != null) {
    await androidPlugin.createNotificationChannel(channel);
  }
}



/// CODE FOR FIREBASE CRASHLYTICS
///
Future<void> _setupFirebaseCrashlytics() async {
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode);
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    } else {
      FirebaseCrashlytics.instance.recordFlutterError(details);
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
}

/// ////////////////////////////////////////
///
BuildContext? dialogCtx;

void showDialogData(String ride_id, dynamic value) {
  final controller = Get.put(AllRidesController());
  UserModel? userModel;
  userModel = Constant.getUserData();
  showDialog(
    context: context,
    useSafeArea: false,
    builder: (BuildContext context) {
      dialogCtx = context;
      return AlertDialog(
        insetPadding: EdgeInsets.all(16.0),
        contentPadding: EdgeInsets.all(16), // Adjust padding if needed
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    ClipOval(
                      // backgroundColor: Colors.blue,
                      child: Image.asset(
                        "assets/images/app_logo.png",
                        width: 40, // required for perfect circle
                        height: 40,
                        fit: BoxFit.contain,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      value['data']['prenom'].toString(),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                Text(
                  '${double.parse(value['data']['distance']).toStringAsFixed(2)}KM',
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '₹${(
                    (value['data']['remaining_payment'] is num
                        ? value['data']['remaining_payment'].toDouble()
                        : double.tryParse(value['data']['remaining_payment'].toString()) ?? 0.0)
                        -
                        (value['data']['advance_payment'] is num
                            ? value['data']['advance_payment'].toDouble()
                            : double.tryParse(value['data']['advance_payment'].toString()) ?? 0.0)
                        +
                        (value['data']['discount'] is num
                            ? value['data']['discount'].toDouble()
                            : double.tryParse(value['data']['discount'].toString()) ?? 0.0)
                ).toStringAsFixed(2)}${[null, '', 'null'].contains(value['data']['payment']?.toString()) ? '' : ' - ${value['data']['payment']}'}',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'PICK UP',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                const Icon(Icons.circle, color: Colors.green, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value['data']['depart_name'].toString(),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                const Icon(Icons.navigation, color: Colors.green),
              ],
            ),
            const SizedBox(height: 16),
            if (value['data']['destination_name'] != null &&
                value['data']['destination_name'].toString().isNotEmpty &&
                value['data']['destination_name'].toString() != 'null')
              const Text(
                'Drop',
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            if (value['data']['destination_name'] != null &&
                value['data']['destination_name'].toString().isNotEmpty &&
                value['data']['destination_name'].toString() != 'null')
              Row(
                children: [
                  Icon(Icons.circle, color: Colors.red, size: 14),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      value['data']['destination_name'].toString(),
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                  Icon(Icons.group, color: Colors.black),
                  SizedBox(width: 8),
                  Icon(Icons.navigation, color: Colors.green),
                ],
              ),
            const SizedBox(height: 16),

            // Row for Accept and Reject buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Reject Button
                ElevatedButton(
                  onPressed: () {
                    buildShowBottomSheet(context, value, controller);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Reject',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
                // Accept Button
                ElevatedButton(
                  onPressed: () async {
                    showDialog(
                      barrierColor: Colors.black26,
                      context: context,
                      builder: (context) {
                        return CustomAlertDialog(
                          title: "Do you want to confirm this booking?".tr,
                          onPressNegative: () {
                            Get.back();
                          },
                          negativeButtonText: 'No'.tr,
                          positiveButtonText: 'Yes'.tr,
                          onPressPositive: () {
                            Map<String, String> bodyParams = {
                              'id_ride': value['data']['id'].toString(),
                              'id_user': value['data']['id_user_app'].toString(),
                              'driver_name': '${userModel!.userData!.prenom.toString()} ${userModel.userData!.nom.toString()}',
                              'lat_conducteur': value['data']['latitude_depart'].toString(),
                              'lng_conducteur': value['data']['longitude_depart'].toString(),
                              'lat_client': value['data']['latitude_arrivee'].toString(),
                              'lng_client': value['data']['longitude_arrivee'].toString(),
                              'from_id': Preferences.getInt(Preferences.userId).toString(),
                              "version": "2",
                            };
                            cancelRepeatingNotification();
                            controller.confirmedRide(bodyParams).then((value) {
                              if (value != null) {
                                Get.back();
                                showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return CustomDialogBox(
                                        title: "Confirmed Successfully".tr,
                                        descriptions: "Ride Successfully confirmed.".tr,
                                        text: "Ok".tr,
                                        onPress: () {
                                          Get.back();
                                          Get.back();
                                          controller.getAllRides();
                                        },
                                        img: Image.asset('assets/images/green_checked.png'),
                                      );
                                    });
                              }
                            });
                          },
                        );
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Accept',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

final resonController = TextEditingController();

buildShowBottomSheet(BuildContext context, dynamic value, AllRidesController controller) {
  UserModel? userModel;
  userModel = Constant.getUserData();
  return showModalBottomSheet(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.only(topRight: Radius.circular(15), topLeft: Radius.circular(15))),
      context: context,
      isDismissible: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return SafeArea(
          child: StatefulBuilder(builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10),
              child: Padding(
                padding: MediaQuery.of(context).viewInsets,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        "Cancel Trip".tr,
                        style: const TextStyle(fontSize: 18, color: Colors.black),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        "Write a reason for trip cancellation".tr,
                        style: TextStyle(color: Colors.black.withOpacity(0.50)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextField(
                        controller: resonController,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey, width: 1.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey, width: 1.0),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: ButtonThem.buildButton(
                                context,
                                title: 'Cancel Trip'.tr,
                                btnHeight: 45,
                                btnWidthRatio: 0.8,
                                btnColor: ConstantColors.primary,
                                txtColor: Colors.white,
                                onPress: () async {
                                  if (resonController.text.isNotEmpty) {
                                    Get.back();
                                    showDialog(
                                      barrierColor: Colors.black26,
                                      context: context,
                                      builder: (context) {
                                        return CustomAlertDialog(
                                          title: "Do you want to reject this booking?".tr,
                                          onPressNegative: () {
                                            Get.back();
                                          },
                                          negativeButtonText: 'No'.tr,
                                          positiveButtonText: 'Yes'.tr,
                                          onPressPositive: () {
                                            Map<String, String> bodyParams = {
                                              'id_ride': value['data']['id'].toString(),
                                              'id_user': value['data']['id_user_app'].toString(),
                                              'name': '${userModel!.userData!.prenom.toString()} ${userModel.userData!.nom.toString()}',
                                              'from_id': Preferences.getInt(Preferences.userId).toString(),
                                              'user_cat': controller.userModel!.userData!.userCat.toString(),
                                              'reason': resonController.text.toString(),
                                              "version": "2",
                                            };
                                            controller.canceledRide(bodyParams).then((value) {
                                              Get.back();
                                              if (value != null) {
                                                resonController.clear();
                                                Get.back();
                                                showDialog(
                                                    context: context,
                                                    builder: (BuildContext context) {
                                                      return CustomDialogBox(
                                                        title: "Reject Successfully".tr,
                                                        descriptions: "Ride Successfully rejected.".tr,
                                                        text: "Ok".tr,
                                                        onPress: () {
                                                          Get.back();
                                                          controller.getAllRides();
                                                        },
                                                        img: Image.asset('assets/images/green_checked.png'),
                                                      );
                                                    });
                                              }
                                            });
                                          },
                                        );
                                      },
                                    );
                                  } else {
                                    ShowToastDialog.showToast("Please enter a reason".tr);
                                  }
                                },
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 5, left: 10),
                              child: ButtonThem.buildBorderButton(
                                context,
                                title: 'Close'.tr,
                                btnHeight: 45,
                                btnWidthRatio: 0.8,
                                btnColor: Colors.white,
                                txtColor: ConstantColors.primary,
                                btnBorderColor: ConstantColors.primary,
                                onPress: () async {
                                  Get.back();
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            );
          }),
        );
      });
}

Future<dynamic> confirmedRide(Map<String, String> bodyParams) async {
  try {
    ShowToastDialog.showLoader("Please wait");
    final response = await http.post(Uri.parse(API.driverRidesById), headers: API.header, body: jsonEncode(bodyParams));
    devlog("MyLogData confirmedRide ==> ${response.body.toString()}");
    Map<String, dynamic> responseBody = json.safeDecode(response.body);
    devlog("MyLogData confirmedRide ==> $responseBody");
    log(responseBody.toString());
    if (response.statusCode == 200 && responseBody['success'] == "success") {
      ShowToastDialog.closeLoader();
      return responseBody;
    } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(responseBody['error']);
    } else {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast('Something want wrong. Please try again later');
    }
  } on TimeoutException catch (e) {
    ShowToastDialog.closeLoader();
    ShowToastDialog.showToast(e.message.toString());
  } on SocketException catch (e) {
    ShowToastDialog.closeLoader();
    ShowToastDialog.showToast(e.message.toString());
  } catch (e) {
    ShowToastDialog.closeLoader();
    ShowToastDialog.showToast(e.toString());
  }
  ShowToastDialog.closeLoader();
  return null;
}

Future<void> _refreshData() async {
  debugPrint("neon -> NOTIFICATION REFRESH DATA FUNCTION CALLED");
  try {
    final ctr = Get.find<AllRidesController>();
    await ctr.getAllRides();
  } catch (e) {
    try {
      final ctr = Get.put<AllRidesController>(AllRidesController());
      await ctr.getAllRides();
    } catch (e) {
      devlog("API call error: $e");
    }
  }
}

BuildContext context = Get.context!;

class MyApp extends StatelessWidget {
  MyApp({super.key});

  Future<void> setupInteractedMessage(BuildContext context) async {
    initialize(context);
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _refreshData();
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      // if (message.notification != null) {
      // devlog("MyNotificationStatus ==> ${message.data['status']}");
      // devlog("MyNotificationStatus ==> ${message.data['status']}");
      // devlog("MyNotificationStatus ==> ${message.data}");
      // devlog("MyNotificationStatus ==> $message");
      // devlog("message.data['status'] == cancel ==> ${message.data['status'] == "cancel"}");
      // devlog("message.data['status'] == dialogCtx ==> ${dialogCtx != null}");

      final status = (message.data['status'] ?? "").toString().toLowerCase();

      if (status == "new") {
        try {
          Map<String, String> bodyParams = {
            'id_ride': message.data['ride_id'] ?? "",
          };
          confirmedRide(bodyParams).then((value) {
            if (value != null) {
              showDialogData(message.data['ride_id'].toString(), value);
            }
          });
        } catch (e) {
          devlogError("error but not harmful : $e");
        }
      } else if (status == "cancel") {
        try {
          if (dialogCtx != null) {
            Navigator.pop(dialogCtx!);
          dialogCtx = null;
          }
        } catch (e) {
          dialogCtx = null;
          devlogError("error but not harmful : $e");
        }
      } else if (status == "payment_qr_complete") {
        try {
          final ridesController = Get.find<AllRidesController>();
          if (ridesController.isRazorpayQrScreenOpen.value) {
            Get.back();
          }
          await ridesController.getAllRides(isBgProcess: false);
        } catch (e) {
          _refreshData();
        }
      }
      else if(status == "payment_advance_complete"){
        final ridesController = Get.find<AllRidesController>();

        await ridesController.getAllRides(isBgProcess: true);
        final ctx = Get.context;
        if (ctx == null) return;
        showDialog(
          context: ctx,
          barrierDismissible: false,
          builder: (BuildContext dialogCtx) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 28),
                  SizedBox(width: 8),
                  Text(
                    "Customer Approved!",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: Text(
                "You can start the ride.",
                style: TextStyle(fontSize: 15),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    "OK",
                    style: TextStyle(
                      color: Color(0xFF1E3A8A),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            );
          },
        );

      }
      else if(message.data['status'].toString() == "Payment of the ride"){
        final ridesController = Get.find<AllRidesController>();

        await ridesController.getAllRides(isBgProcess: true);

      }
      showNoti(message, false);
      // }
      _refreshData();
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      // if (message.notification != null) {
      if (message.data['status'] == "done") {
        await Get.to(ConversationScreen(), arguments: {
          'receiverId': int.parse(json.safeDecode(message.data['message'])['senderId'].toString()),
          'orderId': int.parse(json.safeDecode(message.data['message'])['orderId'].toString()),
          'receiverName': json.safeDecode(message.data['message'])['senderName'].toString(),
          'receiverPhoto': json.safeDecode(message.data['message'])['senderPhoto'].toString(),
        });
      } else if (message.data['status'] == "new" && message.data['status'] == "rejected") {
        await Get.to(MainPage());
      } else if (message.data['type'] == "payment received") {
        MainPageController dashBoardController = Get.put(MainPageController());
        dashBoardController.selectedDrawerIndex.value = 4;
        await Get.to(MainPage());
        // }
      }
      _refreshData();
    });
    await FirebaseMessaging.instance.subscribeToTopic("cabme-driver");
  }

  Future<void> initialize(BuildContext context) async {
    AndroidNotificationChannel channel = const AndroidNotificationChannel(
      'high_importance_channel', // id
      'High Importance Notifications', // title
      description: 'Used for order-related notifications',
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound('order_received'),
    );

    AndroidNotificationChannel channel2 = const AndroidNotificationChannel(
      'high_importance_channel2', // id
      'High Importance Notifications 2', // title
      description: 'Used for order-related notifications',
      importance: Importance.max,
      sound: RawResourceAndroidNotificationSound('ipl_horn'),
    );

    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    var iosInitializationSettings = const DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid, iOS: iosInitializationSettings);
    await flutterNotiPlugin.initialize(initializationSettings, onDidReceiveNotificationResponse: (payload) async {
      final String actionId = payload.actionId ?? '';
      devlog("ignore called with action id : $actionId and payload : $payload");
      if (actionId == "Accept") {
        devlog("accept called 1");
        // handleAcceptAction();
      } else if (actionId == "Ignore") {
        devlog("ignore called 2");
        devlog("repeatingTimer calcelled 2 ignored");
        cancelRepeatingNotification();
      }
    });

    await flutterNotiPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
    await flutterNotiPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel2);
  }

  GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 3), () {
      Preferences.setString(Preferences.languageCodeKey, "en");
      if (Preferences.getString(Preferences.languageCodeKey).toString().isNotEmpty) {
        LocalizationService().changeLocale(Preferences.getString(Preferences.languageCodeKey).toString());
      }
      API.header['accesstoken'] = Preferences.getString(Preferences.accesstoken);
    });
    precacheImage(AssetImage("assets/images/appIcon.png"), context);
    return GetMaterialApp(
      onInit: (() {
        setupInteractedMessage(context);
      }),
      navigatorKey: navigatorKey,
      title: 'ZoCar Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: ConstantColors.primary,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
        primaryTextTheme: GoogleFonts.poppinsTextTheme(),
      ),
      locale: LocalizationService.locale,
      fallbackLocale: LocalizationService.locale,
      translations: LocalizationService(),
      builder: EasyLoading.init(),
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      final isUpdateAvailable = await AppUpgrader.checkUpdate(context);
      if (isUpdateAvailable) return;
      Get.offAll(() => RedirectionScreen());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.white,
      backgroundColor: Color(0xFF1E3A8A),
      body: Center(
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(
            children: [
              Center(child: CupertinoActivityIndicator()),
              Center(
                child: Hero(tag: "kImgZocar", child: Image(width: 50.w, image: AssetImage("assets/images/applogo_transperent_driver.png"))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SplashScreen2 extends StatefulWidget {
  const SplashScreen2({super.key});

  @override
  State<SplashScreen2> createState() => _SplashScreen2State();
}

class _SplashScreen2State extends State<SplashScreen2> with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _backgroundController;
  late AnimationController _textController;
  late AnimationController _shimmerController;
  late AnimationController _particleController;

  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _logoOpacity;
  late Animation<double> _backgroundOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _shimmerPosition;
  late Animation<double> _particleAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startAnimations();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      final isUpdateAvailable = await AppUpgrader.checkUpdate(context);
      if (isUpdateAvailable) return;
      Future.delayed(const Duration(seconds: 1), () async {
        Get.offAll(() => RedirectionScreen());
      });
    });
  }

  void _initAnimations() {
    _logoController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);

    _backgroundController = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);

    _textController = AnimationController(duration: const Duration(milliseconds: 900), vsync: this);

    _shimmerController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);

    _particleController = AnimationController(duration: const Duration(milliseconds: 2000), vsync: this);
    // _logoController = AnimationController(duration: const Duration(milliseconds: 2000), vsync: this);

    _logoScale = Tween<double>(begin: -0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _logoRotation = Tween<double>(begin: -0.8, end: 1).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeInOut),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    // _backgroundController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);

    _backgroundOpacity = Tween<double>(begin: 0.8, end: 0.3).animate(CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut));

    // _textController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
      ),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _textController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );

    // _shimmerController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);

    _shimmerPosition = Tween<double>(begin: -1.0, end: 2.0).animate(CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut));

    // _particleController = AnimationController(duration: const Duration(milliseconds: 3000), vsync: this);

    _particleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _particleController, curve: Curves.easeInOut));
  }

  void _startAnimations() {
    _backgroundController.forward();

    Future.delayed(const Duration(milliseconds: 200), () {
      _logoController.forward();
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      _textController.forward();
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      _shimmerController.repeat(reverse: true);
    });

    Future.delayed(const Duration(milliseconds: 400), () {
      _particleController.repeat();
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _backgroundController.dispose();
    _textController.dispose();
    _shimmerController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _backgroundController,
            builder: (context, child) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(kSplashScreenImagePath, fit: BoxFit.cover),
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(color: Colors.black.withOpacity(_backgroundOpacity.value)),
                  ),
                ],
              );
            },
          ),
          AnimatedBuilder(
            animation: _particleAnimation,
            builder: (context, child) {
              return CustomPaint(painter: ParticlePainter(_particleAnimation.value), size: Size.infinite);
            },
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.orange.withOpacity(0.1), Colors.deepOrange.withOpacity(0.2)],
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _logoScale.value,
                      child: Opacity(
                        opacity: _logoOpacity.value,
                        child: Container(
                          width: 35.w,
                          height: 35.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Colors.orange.shade300, Colors.deepOrange.shade500, Colors.orange.shade700],
                            ),
                            boxShadow: [
                              BoxShadow(color: Colors.orange.withOpacity(0.4), blurRadius: 20, spreadRadius: 5),
                              BoxShadow(color: Colors.deepOrange.withOpacity(0.3), blurRadius: 40, spreadRadius: 10),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Inner glow
                              Container(
                                width: 33.w,
                                height: 33.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(colors: [Colors.white.withOpacity(0.3), Colors.transparent]),
                                ),
                              ),
                              Container(
                                width: 30.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(fit: BoxFit.contain, image: AssetImage(kImgZocarSquare)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 2.h),
                AnimatedBuilder(
                  animation: _textController,
                  builder: (context, child) {
                    return SlideTransition(
                      position: _textSlide,
                      child: FadeTransition(
                        opacity: _textOpacity,
                        child: AnimatedBuilder(
                          animation: _shimmerController,
                          builder: (context, child) {
                            return ShaderMask(
                              shaderCallback: (bounds) {
                                return LinearGradient(
                                  colors: [Colors.white, Colors.white, Colors.white.withOpacity(0.3)],
                                  stops: const [0.0, 0.5, 1.0],
                                  begin: Alignment(-1.0 + _shimmerPosition.value * 2, 0),
                                  end: Alignment(-0.5 + _shimmerPosition.value * 2, 0),
                                ).createShader(bounds);
                              },
                              child: Column(
                                children: [
                                  Text(
                                    "ZoCar",
                                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2),
                                  ),
                                  SizedBox(height: 1.h),
                                  Text(
                                    "Driver",
                                    style: TextStyle(fontSize: 24, color: Colors.orange.shade300, letterSpacing: 1.5, fontWeight: FontWeight.w300),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
                // SizedBox(height: 35),
                // AnimatedBuilder(
                //   animation: _textController,
                //   builder: (context, child) {
                //     return FadeTransition(
                //       opacity: _textOpacity,
                //       child: Column(
                //         children: [
                //           SizedBox(
                //             width: 8.w,
                //             height: 8.w,
                //             child: CircularProgressIndicator(
                //               strokeWidth: 2,
                //               valueColor: AlwaysStoppedAnimation<Color>(Colors.orange.shade300),
                //               backgroundColor: Colors.white.withOpacity(0.2),
                //             ),
                //           ),
                //           SizedBox(height: 3.h),
                //         ],
                //       ),
                //     );
                //   },
                // ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 20.h,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.white.withOpacity(0.1)]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  final double animationValue;

  ParticlePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.orange.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 20; i++) {
      final x = (size.width / 20) * i + (50 * (animationValue + i * 0.1).remainder(1.0));
      final y = size.height * 0.3 + (100 * (animationValue * 0.5 + i * 0.05).remainder(1.0));

      final radius = 1 + (2 * (animationValue + i * 0.1).remainder(1.0));

      canvas.drawCircle(Offset(x.remainder(size.width), y.remainder(size.height)), radius, paint);
    }

    final largePaint = Paint()
      ..color = Colors.deepOrange.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 8; i++) {
      final x = (size.width / 8) * i + (30 * (animationValue * 0.3 + i * 0.2).remainder(1.0));
      final y = size.height * 0.6 + (80 * (animationValue * 0.4 + i * 0.15).remainder(1.0));

      final radius = 2 + (3 * (animationValue * 0.5 + i * 0.1).remainder(1.0));

      canvas.drawCircle(Offset(x.remainder(size.width), y.remainder(size.height)), radius, largePaint);
    }
  }



  @override
  bool shouldRepaint(ParticlePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

class RedirectionScreen extends StatelessWidget {
  const RedirectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: SettingsController(),
      builder: (controller) {
        return Preferences.getBoolean(Preferences.isLogin) ? MainPage() : MobileNumberScreen(isLogin: true);
      },
    );
  }
}
