import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as get_cord_address;
import 'package:get/get.dart';
import 'package:location/location.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/helpers/size_ext.dart';
import 'package:zocar_driver/model/settings_model.dart';
import 'package:zocar_driver/service/api.dart';
import 'package:zocar_driver/themes/constant_colors.dart';
import 'package:zocar_driver/utils/preferences.dart';

import '../helpers/devlog.dart';

class SettingsController extends GetxController {
  Location location = Location();

  @override
  void onInit() async {
    API.header['accesstoken'] = Preferences.getString(Preferences.accesstoken);
    PermissionStatus permissionStatus = await location.hasPermission();
    if (permissionStatus != PermissionStatus.granted) {
      _showPermissionDialog();
    } else {
      getSettingsData();
    }
    super.onInit();
  }

  RxBool isChecked = false.obs;

  void _showPermissionDialog() {


    Get.dialog(
        PopScope(
            canPop: isChecked.value,
            child: AlertDialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 5.h),
              title: const Text(
                'Location Prominent Disclosure – ZoCar Taxi',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              content: Scrollbar(
                child: SingleChildScrollView(
                  child: const Text(
                    'ZoCar Taxi collects and uses your location data, including background location access (even when the app is not actively in use), to provide reliable, safe, and efficient taxi services.\n\n'
                        'The primary purpose of using background location is to obtain live Customer and Driver location for seamless trip management and service delivery.\n\n'
                        'Background location is used for the following features:\n\n'
                        '• Real-time tracking of Customer and Driver location\n'
                        '• Accurate ETA (Estimated Time of Arrival) calculation\n'
                        '• Location-based driver–customer matching\n'
                        '• Route optimization for faster and more efficient trips\n'
                        '• Safety features and emergency assistance during rides\n\n'
                        'By enabling location access, you help ZoCar Taxi ensure a smooth, transparent, and secure ride experience.',
                    style: TextStyle(height: 1.4),
                  ),
                ),
              ),
              // Get.dialog(
              //     AlertDialog(
              //       title: Text('Location Prominent Disclosure!'),
              //       content: Text(
              //           'Our app collects and uses your location data in the background, even when the app is in backgroud, to provide enhanced location-based services and improve user experience. The primary purpose of using background location is to obtain Customer/Driver live location. Features that utilize background location include :\n\n'
              //           '\u2022'
              //           'Real-time tracking of Customer/Driver location\n'
              //           '\u2022'
              //           'Accurate ETA calculations\n'
              //           '\u2022'
              //           'Location-based service matching\n'
              //           '\u2022'
              //           'Route optimization\n'
              //           '\u2022'
              //           'Safety and emergency assistance features'),
              actions: [
            Obx(() => Row(
                  children: [
                    Checkbox(
                      value: isChecked.value,
                      onChanged: (bool? value) {
                        isChecked.value = value!;
                      }, // Define a variable to store checkbox state
                    ),
                    Text('I Agree'),
                  ],
                )),
            TextButton(
              child: Text('OK'),
              onPressed: () async {
                if (isChecked.value) {
                  Get.back(); // Close dialog if checkbox is checked
                  // return; // Exit the function after closing dialog
                  PermissionStatus permissionStatus = await location.requestPermission();
                  if (permissionStatus == PermissionStatus.granted) {
                    getSettingsData();
                  }
                } else {
                  ShowToastDialog.showToast('Please check I Agree with Disclosure');
                }
              },
            ),
          ],
        )),
        barrierDismissible: false);
  }

  Future<SettingsModel?> getSettingsData() async {
    try {
      // ShowToastDialog.showLoader("Please waittt");
      final response = await http.get(
        Uri.parse(API.settings),
        headers: API.authheader,
      );
      devlog("SettingsData response.body ==> ${response.body.toString()}");
      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        // ShowToastDialog.closeLoader();
        log(responseBody.toString());
        devlog("SettingsData ==> ${responseBody.toString()}");
        SettingsModel model = SettingsModel.fromJson(responseBody);
        Constant.parcelActive = model.data!.parcelActive!;
        // if (model.data!.driverappColor != "#0000ff") {
        ConstantColors.primary = Color(int.parse(model.data!.driverappColor!.replaceFirst("#", "0xff")));
        // }
        Constant.distanceUnit = model.data!.deliveryDistance!;
        // Constant.appVersion = model.data!.appVersion.toString();
        Constant.decimal = model.data!.decimalDigit!;
        // Constant.taxList = model.data!.taxModel!;
        // Constant.taxType = model.data!.taxType!;
        // Constant.taxName = model.data!.taxName!;

        // Constant.taxValue = model.data!.taxValue!;
        //Constant.currency = model.data!.currency!;
        Constant.symbolAtRight = model.data!.symbolAtRight! == 'true' ? true : false;
        Constant.kGoogleApiKey = model.data!.googleMapApiKey!;
        Constant.contactUsEmail = model.data!.contactUsEmail!;
        Constant.contactUsAddress = model.data!.contactUsAddress!;
        Preferences.setString(Preferences.contactUsEmail, model.data!.contactUsEmail!);
        Preferences.setString(Preferences.contactUsAddress, model.data!.contactUsAddress!);
        Preferences.setString(Preferences.contactUsPhone, model.data!.contactUsPhone!);
        //Constant.minimumWalletBalance = model.data!.minimumDepositAmount!;
        Constant.contactUsPhone = model.data!.contactUsPhone!;
        Constant.rideOtp = model.data!.showRideOtp!;
        devlog("SettingsData model ==> ${model.data!.showRideOtp!}");
        devlog("SettingsData Constant ==> ${Constant.rideOtp}");
        Constant.driverLocationUpdateUnit = model.data!.driverLocationUpdate!;
        Constant.mapType = model.data!.mapType!;
        Constant.minimumWithdrawalAmount = model.data!.minimumWithdrawalAmount!;
        Constant.deliveryChargeParcel = model.data!.deliveryChargeParcel!;
        Constant.allTaxList = model.data!.taxModel!;
        Constant.parcelPerWeightCharge = model.data!.parcelPerWeightCharge!;
        LocationData location = await Location().getLocation();
        List<get_cord_address.Placemark> placeMarks = await get_cord_address.placemarkFromCoordinates(location.latitude ?? 0.0, location.longitude ?? 0.0);
        Constant.taxList.clear();
        for (var i = 0; i < model.data!.taxModel!.length; i++) {
          if (placeMarks.first.country.toString().toUpperCase() == model.data!.taxModel![i].country!.toUpperCase()) {
            Constant.taxList.add(model.data!.taxModel![i]);
          }
        }
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        // ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error']);
      } else {
        // ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Something want wrong. Please try again later');
        throw Exception('Failed to load album');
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
}
