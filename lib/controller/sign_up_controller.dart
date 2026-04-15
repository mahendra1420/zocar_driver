import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/model/user_model.dart';
import 'package:zocar_driver/service/api.dart';
import 'package:zocar_driver/utils/preferences.dart';

class SignUpController extends GetxController {
  onInit() {
    getZones();
    super.onInit();
  }

  List<(String, String)> zones = [];

  bool zonesLoading = true;

  Future<UserModel?> signUp(Map<String, String> bodyParams) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.userSignUP), headers: API.authheader, body: jsonEncode(bodyParams));

      debugPrint(response.toString());
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200) {
        ShowToastDialog.closeLoader();
        if (responseBody['success'] == "Failed") {
          ShowToastDialog.showToast(responseBody['error']);
        } else {
          Preferences.setString(Preferences.accesstoken, responseBody['data']['accesstoken'].toString());
          API.header['accesstoken'] = Preferences.getString(Preferences.accesstoken);

          return UserModel.fromJson(responseBody);
        }
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Something went wrong. Please try again later');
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
      log(e.toString());
    }
    ShowToastDialog.closeLoader();
    return null;
  }

  Future<void> getZones() async {
    try {
      final response = await http.get(Uri.parse(API.getZones), headers: API.authheader);
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      zonesLoading = false;
      if (response.statusCode == 200) {
        if (responseBody['success'] == "Failed") {
          ShowToastDialog.showToast(responseBody['error']);
        } else {
          final data = responseBody['data'];
          if (data is List) {
            zones = data.map<(String, String)>((e) => (e['id']?.toString() ?? '', e['name']?.toString() ?? '')).toList();
            update();
          }
        }
      } else {
        ShowToastDialog.showToast('Something went wrong. Please try again later');
      }
    } catch (e) {
      ShowToastDialog.showToast(e.toString());
    }
    return null;
  }
}
