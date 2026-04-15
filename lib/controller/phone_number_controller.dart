import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/model/user_model.dart';
import 'package:zocar_driver/page/auth_screens/otp_screen.dart';
import 'package:zocar_driver/service/api.dart';

import '../helpers/devlog.dart';

class ResponseModel {
  final String success;
  final String error;
  final bool data;

  ResponseModel({
    required this.success,
    required this.error,
    required this.data,
  });

  factory ResponseModel.fromJson(Map<String, dynamic> json) {
    return ResponseModel(
      success: json['success'] ?? '',
      error: json['error']?.toString() ?? '',
      data: json['data'] ?? false,
    );
  }
}

class OtpResponseModel {
  final String success;
  final String? error;
  final String message;

  OtpResponseModel({
    required this.success,
    this.error,
    required this.message,
  });

  factory OtpResponseModel.fromJson(Map<String, dynamic> json) {
    return OtpResponseModel(
      success: json['success'] ?? '',
      error: json['error']?.toString(),
      message: json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'error': error,
      'message': message,
    };
  }
}

class PhoneNumberController extends GetxController {
  RxString phoneNumber = "".obs;
  RxBool phoneNumberValid = false.obs;

  sendCodeFireBase(String phoneNumber) async {
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) {},
      verificationFailed: (FirebaseAuthException e) {
        ShowToastDialog.closeLoader();

        if (e.code == 'invalid-phone-number') {
          ShowToastDialog.showToast("The provided phone number is not valid.");
        } else {
          ShowToastDialog.showToast(e.code.toString());
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        ShowToastDialog.closeLoader();
        Get.to(OtpScreen(
          phoneNumber: phoneNumber,
          verificationId: verificationId,
        ));
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  sendCode(String phoneNumber) async {
    try {
      Map<String, String> bodyParams = {
        'mobile': phoneNumber.toString(),
        'type': "driver",
      };
      ShowToastDialog.showLoader("Please wait");
      devlog("sendCode url ==> ${API.userLoginOtp}");
      final response = await http.post(Uri.parse(API.userLoginOtp), headers: API.authheader, body: jsonEncode(bodyParams));
      devlog("sendCode body ==> ${response.body.toString()}");
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200 && responseBody['success'] == "success") {
        ShowToastDialog.closeLoader();
        Get.to(OtpScreen(
          phoneNumber: phoneNumber,
          verificationId: "customer",
        ));
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error']);
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Something want wrong. Please try again later');
        throw Exception('Failed to load album');
      }
    } on TimeoutException catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    }
    return null;
  }

  Future<OtpResponseModel?> sendVerifyCode(String otp, {bool loader = true}) async {
    OtpResponseModel? data;
    try {
      Map<String, String> bodyParams = {
        'mobile': phoneNumber.toString(),
        'type': "driver",
        'otp': otp,
      };
      if (loader) ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.userLoginVerifyOtp), headers: API.authheader, body: jsonEncode(bodyParams));
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      data = OtpResponseModel.fromJson(responseBody);
      if (response.statusCode == 200) {
        devlog("phoneNumberIsExit phoneNumberIsExit sendVerifyCodesuccess==> ${response.body.toString()}");
        if (loader) ShowToastDialog.closeLoader();
        return data;
      } else {
        if (loader) ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Something want wrong. Please try again later');
        throw Exception('Failed to load album');
      }
    } on TimeoutException catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    } catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    }
    return data;
  }

  Future<ResponseModel?> phoneNumberIsExit(Map<String, String> bodyParams, {bool loader = true}) async {
    ResponseModel? data;
    try {
      if (loader) ShowToastDialog.showLoader("Please wait");
      devlog("MyLogData URL ==> ${API.getExistingUserOrNot}");
      devlog("MyLogData URL ==> ${API.header}");
      devlog("MyLogData URL ==> ${jsonEncode(bodyParams)}");
      final response = await http.post(Uri.parse(API.getExistingUserOrNot), headers: API.header, body: jsonEncode(bodyParams));
      log("---->");
      log(bodyParams.toString());
      log(response.body);
      Map<String, dynamic> responseBody = jsonDecode(response.body);
      devlog("MyLogData phoneNumberIsExit ==> $responseBody");
      data = ResponseModel.fromJson(responseBody);
      devlog("MyLogData phoneNumberIsExit ==> ${data.error}");

      if (response.statusCode == 200) {
        if (loader) ShowToastDialog.closeLoader();
        return data;
      } else {
        if (loader) ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Something want wrong. Please try again later');
        throw Exception('Failed to load album');
      }
    } on TimeoutException catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    } catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    }
    return data;
  }

  Future<UserModel?> getDataByPhoneNumber(Map<String, String> bodyParams, {bool loader = true}) async {
    UserModel? data;
    try {
      if (loader) ShowToastDialog.showLoader("Please wait");
      devlog("MyLogData URL ==> ${API.getProfileByPhone}");
      devlog("MyLogData URL ==> ${API.header}");
      devlog("MyLogData URL ==> ${jsonEncode(bodyParams)}");
      final response = await http.post(Uri.parse(API.getProfileByPhone), headers: API.header, body: jsonEncode(bodyParams));
      log(response.body);
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      devlog("MyLogData DataByPhoneNumber( ==> $responseBody");
      devlog("MyLogData jsonEncode(bodyParams)( ==> ${jsonEncode(bodyParams)}");
      data = UserModel.fromJson(responseBody);
      if (response.statusCode == 200) {
        if (loader) ShowToastDialog.closeLoader();
        return data;
      } else {
        if (loader) ShowToastDialog.closeLoader();
        throw Exception('Something want wrong. Please try again later');
      }
    } on TimeoutException catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    } catch (e) {
      if (loader) ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    }
    return data;
  }
}
