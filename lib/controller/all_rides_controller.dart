import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/model/ride_model.dart';
import 'package:zocar_driver/model/trancation_model.dart';
import 'package:zocar_driver/model/user_model.dart';
import 'package:zocar_driver/service/api.dart';
import 'package:zocar_driver/utils/preferences.dart';

import '../helpers/devlog.dart';
import '../model/payment_setting_model.dart';
import '../model/ride_details_model.dart';
import '../model/tax_model.dart';
import 'main_page_controller.dart';

class AllRidesController extends GetxController {
  /// Cache `set_extra_amount` success per ride so that if payment fails,
  /// driver can retry payment without re-entering extra fields.
  final Map<String, String> extraAmountKeyByRideId = {};
  final Map<String, double> extraAdvanceOverrideByRideId = {};
  final Map<String, double> remainingPaymentByRideId = {};

  void clearExtraAmountCacheForRide(String rideId) {
    extraAmountKeyByRideId.remove(rideId);
    extraAdvanceOverrideByRideId.remove(rideId);
    remainingPaymentByRideId.remove(rideId);
  }
  var isLoading = true.obs;
  var rideList = <RideData>[].obs;

  /// Used by FCM flow: if QR screen is open and payment completes,
  /// we auto-close it and refresh rides.
  final RxBool isRazorpayQrScreenOpen = false.obs;

  bool get isAnyActiveRidePresent {
    // for (var ride in rideList) {
    //   if (ride.isActiveRide) {
    //     return true;
    //   }
    // }
    return rideList.any((ride) => ride.isActiveRide);

  }

  RxBool cash = false.obs;
  RxBool wallet = false.obs;
  RxBool stripe = false.obs;
  RxBool razorPay = false.obs;
  RxBool payTm = false.obs;
  RxBool paypal = false.obs;
  RxBool payStack = false.obs;
  RxBool flutterWave = false.obs;
  RxBool mercadoPago = false.obs;
  RxBool payFast = false.obs;


  String? paymentMethod;
  var paymentSettingModel = PaymentSettingModel().obs;
  RxString selectedRadioTile = "".obs;
  RxString paymentMethodId = "".obs;
  var walletAmount = "0.0".obs;
  RxDouble subTotalAmount = 0.0.obs;
  RxDouble tipAmount = 0.0.obs;
  RxDouble advanceAmount = 0.0.obs;
  RxDouble taxAmount = 0.0.obs;
  RxDouble discountAmount = 0.0.obs;
  RxDouble adminCommission = 0.0.obs;
  RxString selectedPromoCode = "".obs;
  RxString selectedPromoValue = "".obs;
  RxString selectedPromoId = "".obs;
  RxString selectedAssignId = "".obs;
  var data = RideData().obs;

  getArgument() async {
    subTotalAmount.value = 0.0;
    tipAmount.value = 0.0;
    discountAmount.value = 0.0;
    taxAmount.value = 0.0;
    adminCommission.value = 0.0;
    advanceAmount.value = 0.0;
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      data.value = argumentData["rideData"];

      devlog(" data.value  data.value ${data.value}");
      selectedRadioTile.value = data.value.payment.toString();
      subTotalAmount.value = double.parse(data.value.farePrice.toString());
      advanceAmount.value = double.parse(data.value.advancePayment.toString());
      // taxAmount.value = double.parse(Constant.taxValue ?? "0.0");

      if (selectedRadioTile.value == "Wallet") {
        wallet.value = true;
      } else if (selectedRadioTile.value == "Cash") {
        cash.value = true;
      } else if (selectedRadioTile.value == "Stripe") {
        stripe.value = true;
      } else if (selectedRadioTile.value == "PayStack") {
        payStack.value = true;
      } else if (selectedRadioTile.value == "FlutterWave") {
        flutterWave.value = true;
      } else if (selectedRadioTile.value == "RazorPay") {
        razorPay.value = true;
      } else if (selectedRadioTile.value == "PayFast") {
        payFast.value = true;
      } else if (selectedRadioTile.value == "PayTm") {
        payTm.value = true;
      } else if (selectedRadioTile.value == "MercadoPago") {
        mercadoPago.value = true;
      } else if (selectedRadioTile.value == "PayPal") {
        paypal.value = true;
      }
    }
    getAmount();
    if (data.value.paymentStatus == "yes" &&
        data.value.id != null &&
        data.value.id.toString().isNotEmpty) {
      print("data.value.id.toString().isNotEmpty ----> ${data.value.id.toString().isNotEmpty}");
    getRideDetailsData(data.value.id.toString());
    }
    if (data.value.paymentStatus != "yes") {
      for (var i = 0; i < Constant.taxList.length; i++) {
        if (Constant.taxList[i].statut == 'yes') {
          if (Constant.taxList[i].type == "Fixed") {
            taxAmount.value += double.parse(Constant.taxList[i].value.toString());
          } else {
            taxAmount.value += ((subTotalAmount.value - discountAmount.value) * double.parse(Constant.taxList[i].value!.toString())) / 100;
          }
        }
      }
    }
    update();
  }

  Future<dynamic> getAmount() async {
    try {
      final String walletUserId = (data.value.idUserApp?.isNotEmpty ?? false)
          ? data.value.idUserApp!
          : Preferences.getInt(Preferences.userId).toString();
      final response = await http.get(
        Uri.parse("${API.wallet}?id_user=$walletUserId&user_cat=user_app"),
        headers: API.header,
      );
      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        walletAmount.value = responseBody['data']['amount']?.toString() ?? "0";
        devlog("wallet fetched for user_app id: $walletUserId -> ${walletAmount.value}");
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
      } else {
        ShowToastDialog.showToast('Something went wrong. Please try again later');
        throw Exception('Something went wrong.!');
      }
    } on TimeoutException catch (e) {
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      ShowToastDialog.showToast(e.toString());
    } catch (e) {
      ShowToastDialog.closeLoader();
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


  Future<dynamic> getRideDetailsData(String id) async {
    try {
      final response = await http.get(Uri.parse("${API.rideDetails}?ride_id=$id"), headers: API.header);
      log("dfhdkfhskdjfhskdjhf " + response.body);

      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        RideDetailsModel rideDetailsModel = RideDetailsModel.fromJson(responseBody);

        subTotalAmount.value = double.parse(rideDetailsModel.rideDetailsdata!.montant.toString());
        tipAmount.value = double.parse(rideDetailsModel.rideDetailsdata!.tipAmount.toString());
        discountAmount.value = double.parse(rideDetailsModel.rideDetailsdata!.discount.toString());
        for (var i = 0; i < rideDetailsModel.rideDetailsdata!.taxModel!.length; i++) {
          if (rideDetailsModel.rideDetailsdata!.taxModel![i].statut! == 'yes') {
            if (rideDetailsModel.rideDetailsdata!.taxModel![i].type == "Fixed") {
              taxAmount.value += double.parse(rideDetailsModel.rideDetailsdata!.taxModel![i].value.toString());
            } else {
              taxAmount.value += ((subTotalAmount.value - discountAmount.value) * double.parse(rideDetailsModel.rideDetailsdata!.taxModel![i].value!.toString())) / 100;
            }
          }
        }
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        ShowToastDialog.showToast(responseBody['error']?.toString() ?? 'Something went wrong. Please try again later');
      } else {
        ShowToastDialog.showToast('Something went wrong. Please try again later');
        // throw Exception('Something went wrong.!');
      }
    } on TimeoutException catch (e) {
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      ShowToastDialog.showToast(e.toString());
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    }
    return null;
  }

  double calculateTax({TaxModel? taxModel}) {
    double tax = 0.0;
    if (taxModel != null && taxModel.statut == 'yes') {
      if (taxModel.type.toString() == "Fixed") {
        tax = double.parse(taxModel.value.toString());
      } else {
        tax = ((subTotalAmount.value - discountAmount.value) * double.parse(taxModel.value!.toString())) / 100;
      }
    }
    return tax;
  }


  double getTotalAmount() {
    // if (Constant.taxType == "Percentage") {
    //   taxAmount.value = Constant.taxValue != 0
    //       ? (subTotalAmount.value - discountAmount.value) *
    //           double.parse(Constant.taxValue.toString()) /
    //           100
    //       : 0.0;
    // } else {
    //   taxAmount.value = Constant.taxValue != 0
    //       ? double.parse(Constant.taxValue.toString())
    //       : 0.0;
    // }
    // if (paymentSettingModel.value.tax!.taxType == "percentage") {
    //   taxAmount.value = paymentSettingModel.value.tax!.taxAmount != null
    //       ? (subTotalAmount.value - discountAmount.value) *
    //           double.parse(
    //               paymentSettingModel.value.tax!.taxAmount.toString()) /
    //           100
    //       : 0.0;
    // } else {
    //   taxAmount.value = paymentSettingModel.value.tax!.taxAmount != null
    //       ? double.parse(paymentSettingModel.value.tax!.taxAmount.toString())
    //       : 0.0;
    // }

    // devlog("subTotalAmount $subTotalAmount");
    // devlog("subTotalAmount $discountAmount");
    // devlog("subTotalAmount $tipAmount.");
    // devlog("subTotalAmount $advanceAmount");
    // devlog("subTotalAmount $taxAmount");
    return (subTotalAmount.value - discountAmount.value) +
        tipAmount.value + /*advanceAmount.value +*/
        taxAmount.value;
  }


  Timer? timer;
  RxString totalEarn = "0".obs;

  @override
  void onInit() {
    // paymentSettingModel.value = MainPageController.getPaymentSetting();

    // ✅ If still empty (first install), wait for MainPageController to finish
    // then re-read. No loader, no await, no blocking.
    if (paymentSettingModel.value.cash == null &&
        paymentSettingModel.value.myWallet == null &&
        paymentSettingModel.value.razorpay == null) {

      devlog("⏳ Payment settings not in prefs yet — will retry after 3s");

      Future.delayed(const Duration(seconds: 1), () {
        paymentSettingModel.value = MainPageController.getPaymentSetting();
        devlog("🔄 Retried. cash: ${paymentSettingModel.value.cash?.isEnabled}");
        devlog("🔄 Retried. wallet: ${paymentSettingModel.value.myWallet?.isEnabled}");
        devlog("🔄 Retried. razorpay: ${paymentSettingModel.value.razorpay?.isEnabled}");
      });
    }
    getAllRides(isBgProcess: false);
    getUserData();
    timer ??= Timer.periodic(const Duration(seconds: 20), (timer) {
      getAllRides();
    });
    getArgument();
    super.onInit();
  }

  @override
  void onClose() {
    if (timer != null) {
      timer!.cancel();
    }
    super.onClose();
  }

  UserModel? userModel;

  getUserData() async {
    try {
      userModel = Constant.getUserData();

      final response = await http.get(Uri.parse("${API.walletHistory}?id_diver=${Preferences.getInt(Preferences.userId)}"), headers: API.header);

      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      devlog("MyLogData accesstoken ==> ${Preferences.getString(Preferences.accesstoken)}");
      devlog("MyLogData UsrData ==> $responseBody");
      devlog("MyLogData userId ==> ${Preferences.getInt(Preferences.userId)}");
      if (response.statusCode == 200 && responseBody['success'] == "success") {
        TruncationModel model = TruncationModel.fromJson(responseBody);
        totalEarn.value = model.totalEarnings!.toString();
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {} else {}
    } catch(e){
      ///
      ///
      devlogError("error in get user data at all rides controller");
    }
  }

  int page = 1;
  final int perPage = 5;

  RxBool isPaginating = false.obs;
  RxBool hasMore = true.obs;

  void resetPagination() {
    page = 1;
    devlog("pagination reset called");
  }

  Future<void> getAllRides({bool isBgProcess = true, bool isPaginate = false}) async {
    // Pagination handling
    devlog("getAllRides called with isBgProcess : $isBgProcess & isPaginate : $isPaginate : page : $page");
    devlog("before increment page : $page");
    if (isPaginate) {
      page = page + 1;
      devlog("after increment page : $page");
    } else if (!isBgProcess) {
      resetPagination();
    }
    devlog("getAllRides called with isBgProcess : $isBgProcess & isPaginate : $isPaginate : page : $page");

    String url = "${API.driverAllRides}"
        "?id_driver=${Preferences.getInt(Preferences.userId)}"
        "&per_page=$perPage";

    url = "$url&page=${isPaginate ? page : 1}";

    try {
      devlog("NewRide URL => $url");

      final response = await http.get(
        Uri.parse(url),
        headers: API.header,
      );

      final Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        final RideModel model = RideModel.fromJson(responseBody);
        final List<RideData> newData = model.data ?? [];

        /// Pagination → Append
        if (isPaginate) {
          ShowToastDialog.showToast("pagination :page : $page");
          rideList.addAll(newData);
          hasMore.value = (model.pagination?.currentPage ?? 0) < (model.pagination?.lastPage ?? 0);
        }

        /// Background refresh → Update by ID
        // else if (isBgProcess) {
        //   final existingIds = rideList.map((e) => e.id).toSet();
        //
        //   // Insert only NEW rides at top
        //   final newItems = newData.where((e) => !existingIds.contains(e.id)).toList();
        //
        //   if (newItems.isNotEmpty) {
        //     rideList.insertAll(0, newItems);
        //   }
        //
        //   // Update existing rides
        //   for (int i = 0; i < rideList.length; i++) {
        //     final updated = newData.firstWhereOrNull(
        //       (e) => e.id == rideList[i].id,
        //     );
        //     if (updated != null) {
        //       rideList[i] = updated;
        //     }
        //   }
        // }
        /// Background refresh → Sync by ID (ADD + UPDATE + REMOVE)
        else if (isBgProcess) {
          final int pageSize = perPage;

          /// 1. Page-1 from API is the source of truth
          final List<RideData> newFirstPage = newData;

          /// 2. Existing page-2+
          final List<RideData> remainingPages = rideList.skip(pageSize).toList();

          /// 3. Remove duplicates from page-2+
          final Set<String> firstPageIds = newFirstPage.map((e) => e.id!).toSet();

          remainingPages.removeWhere(
            (e) => firstPageIds.contains(e.id),
          );

          /// 4. Merge back
          rideList
            ..clear()
            ..addAll(newFirstPage)
            ..addAll(remainingPages);
        }

        /// Normal load → Replace
        else {
          rideList.value = newData;
        }
      } else {
        if (!isPaginate && !isBgProcess) {
          rideList.clear();
        }
      }
    } catch (e) {
      devlog("NewRide Error => ${e.toString()}");
    } finally {
      isLoading.value = false;
      isPaginating.value = false;
      ShowToastDialog.closeLoader();
    }
  }

  // int page = 1;
  // int per_page = 10;
  //
  // void resetPagination() {
  //   page = 1;
  // }
  //
  // Future<dynamic> getAllRides({required bool isBgProcess, required bool isPaginate}) async {
  //   if (isPaginate) {
  //     page += 1;
  //   } else if (!isBgProcess) {
  //     resetPagination();
  //   }
  //   String url = "${API.driverAllRides}?id_driver=${Preferences.getInt(Preferences.userId)}&per_page=$per_page";
  //   if (!isBgProcess) {
  //     url = url + "&page=$page";
  //   }
  //   try {
  //     devlog("MyLogData NewRide URL ==> ${API.driverAllRides}");
  //     devlog("MyLogData NewRide header ==> ${API.header}");
  //     devlog("MyLogData NewRide userId ==> ${Preferences.getInt(Preferences.userId)}");
  //     final response = await http.get(Uri.parse(url), headers: API.header);
  //     devlog("MyLogData NewRide model.message ==> ${response.body}");
  //     Map<String, dynamic> responseBody = json.safeDecode(response.body);
  //     if (response.statusCode == 200 && responseBody['success'] == "success") {
  //       isLoading.value = false;
  //       RideModel model = RideModel.fromJson(responseBody);
  //       rideList.value = model.data!;
  //       ShowToastDialog.closeLoader();
  //     } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
  //       devlog("MyLogData NewRide Failed");
  //       rideList.clear();
  //       isLoading.value = false;
  //       ShowToastDialog.closeLoader();
  //     } else {
  //       devlog("MyLogData NewRide ELSE OUT");
  //       isLoading.value = false;
  //       ShowToastDialog.showToast('Unauthorized');
  //       ShowToastDialog.closeLoader();
  //     }
  //   } catch (e) {
  //     ShowToastDialog.closeLoader();
  //     devlog("MyLogData NewRide catch ${e.toString()}");
  //     // ShowToastDialog.showToast(e.toString());
  //   }
  //   return null;
  // }

  TextEditingController otpController = TextEditingController();

  Future<dynamic> feelNotSafe(Map<String, dynamic> bodyParams) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.feelSafeAtDestination), headers: API.header, body: jsonEncode(bodyParams));
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200) {
        ShowToastDialog.closeLoader();
        return responseBody;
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

  Future<dynamic> confirmedRide(Map<String, String> bodyParams) async {
    print("111111");
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.conformRide), headers: API.header, body: jsonEncode(bodyParams));
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      devlog("MyLogData confirmedRide ==> $responseBody");
      log(responseBody.toString());
      if (response.statusCode == 200 && responseBody['refresh'] == true) {
        print("2222222");
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error'].toString());
        Get.back();
        Get.back();
        await getAllRides(isBgProcess: false);
        ShowToastDialog.showToast(responseBody['error'].toString());
      } else if (response.statusCode == 200 && responseBody['success'] == "success") {
        ShowToastDialog.closeLoader();
        return responseBody;
      }
      else if (response.statusCode == 200 && responseBody['success'] == "Failed" && responseBody['error'] ==  "Sorry, your time to accept the ride has expired!") {
        Get.back();
        Get.back();
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error']);
      }
      else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error']);
      }
      else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Something want wrong. Please try again later');
        throw Exception('Failed to load album');
      }
    } on TimeoutException catch (e) {
      print("MyLogData confirmedRide TimeoutException1 ==> ${e.message}");
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on SocketException catch (e) {
      print("MyLogData confirmedRide SocketException ==> ${e.message}");
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.message.toString());
    } on Error catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    }
    ShowToastDialog.closeLoader();
    return null;
  }

  Future<dynamic> canceledRide(Map<String, String> bodyParams) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.rejectRide), headers: API.header, body: jsonEncode(bodyParams));
      devlog("canceledRide ==> ${response.body}");
      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['refresh'] == true) {
        print("2222222");
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error'].toString());
        Get.back();
        Get.back();
        await getAllRides(isBgProcess: false);
        ShowToastDialog.showToast(responseBody['error'].toString());
      } else if (response.statusCode == 200 && responseBody['success'] == "success") {
        ShowToastDialog.closeLoader();
        await getAllRides(isBgProcess: false);
        return responseBody;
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
    }
    ShowToastDialog.closeLoader();
    return null;
  }

  Future<dynamic> setOnRideRequest(Map<String, String> bodyParams) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.onRideRequest), headers: API.header, body: jsonEncode(bodyParams));
      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        ShowToastDialog.closeLoader();
        getAllRides();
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
    }  catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast(e.toString());
    }
    ShowToastDialog.closeLoader();
    return null;
  }

  Future<dynamic> setCompletedRequest(Map<String, String?> bodyParams, RideData data) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.setCompleteRequest), headers: API.header, body: jsonEncode(bodyParams));
      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        if (data.rideType!.toString() == "driver") {
          await cashPaymentRequest(data);
        }
        ShowToastDialog.closeLoader();
        getAllRides();
        return responseBody;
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
    }
    ShowToastDialog.closeLoader();
    return null;
  }

  Future<String?> setExtraAmountRequest(Map<String, dynamic> bodyParams) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.post(
        Uri.parse(API.setExtraAmount),
        headers: API.header,
        body: jsonEncode(bodyParams),
      );
      final Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        ShowToastDialog.closeLoader();
        // API may return key in different shapes; handle common ones.
        // If backend doesn't return any explicit key, fallback to ride_id (present in current response).
        final dynamic key = responseBody['key'] ??
            responseBody['extra_amount_key'] ??
            responseBody['data']?['key'] ??
            responseBody['data']?['extra_amount_key'] ??
            responseBody['data']?['ride_id'] ??
            responseBody['ride_id'];
        final keyString = key?.toString();
        final rideId = (bodyParams['id_ride'] ?? '').toString();
        if (rideId.isNotEmpty && keyString != null && keyString.isNotEmpty) {
          getAllRides();
          extraAmountKeyByRideId[rideId] = keyString;
          final adv = num.tryParse(
                  (bodyParams['extra_advance_amount_taken_by_driver'] ?? '0')
                      .toString())
              ?.toDouble();
          if (adv != null) {
            extraAdvanceOverrideByRideId[rideId] = adv;
          }
          final remainingPayment = num.tryParse(
                  (responseBody['data']?['remaining_payment'] ?? '0')
                      .toString())
              ?.toDouble();
          if (remainingPayment != null) {
            remainingPaymentByRideId[rideId] = remainingPayment;
          }
        }
        return keyString;
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error']?.toString() ?? 'Failed');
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
    return null;
  }

  Future<dynamic> verifyOTP({required String userId, required String rideId}) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.get(Uri.parse("${API.rideOtpVerify}?id_user_app=$userId&otp=${otpController.text.toString()}&ride_id=$rideId&ride_type="), headers: API.header);
      devlog("==========${response.request}");
      devlog("==========${response.body}");
      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        ShowToastDialog.closeLoader();
        return responseBody;
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        await http.get(Uri.parse("${API.reGenerateOtp}?id_user_app=$userId&ride_id=$rideId"), headers: API.header);

        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error'].toString());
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

  Future<dynamic> cashPaymentRequest(RideData data) async {
    List taxList = [];

    for (var v in Constant.taxList) {
      taxList.add(v.toJson());
    }
    Map<String, dynamic> bodyParams = {
      'id_ride': data.id.toString(),
      'id_driver': data.idConducteur.toString(),
      'id_user_app': data.idUserApp.toString(),
      'amount': data.montant.toString(),
      'paymethod': "Cash",
      'discount': data.discount.toString(),
      'tip': data.tipAmount.toString(),
      'tax': taxList,
      'transaction_id': DateTime.now().microsecondsSinceEpoch.toString(),
      'commission': Preferences.getString(Preferences.admincommission),
      'payment_status': "success",
    };
    try {
      // ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.payRequestCash), headers: API.header, body: jsonEncode(bodyParams));

      log('--------${response.body}');
      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'].toString().toLowerCase() == "Success".toString().toLowerCase()) {
        ShowToastDialog.showToast("Successfully completed");

        Get.back();
        // ShowToastDialog.closeLoader();

        return responseBody;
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
    }
    // ShowToastDialog.closeLoader();
    return null;
  }

  Future<dynamic> cashPaymentRequest1(Map<String, dynamic> bodyParams) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.payRequestCashNew), headers: API.header, body: jsonEncode(bodyParams));

      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'].toString().toLowerCase() == "Success".toString().toLowerCase()) {
        // transactionAmountRequest();
        ShowToastDialog.closeLoader();
        return responseBody;
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error']);
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Something went wrong. Please try again later');
        throw Exception('Something went wrong.!');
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
    }
    ShowToastDialog.closeLoader();
    return null;
  }


  Future<String?> createRazorpayQrImageUrl({required String rideId,required amount}) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      String basicAuth = 'Basic ' +
          base64Encode(utf8.encode('${MainPageController.getPaymentSetting().razorpay?.key ?? ""}:${MainPageController.getPaymentSetting().razorpay?.secretKey ?? ""}'));

      final response = await http.post(
        Uri.parse(API.razorpayQrCode),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': basicAuth,
        },
        body: jsonEncode({
          "type": "upi_qr",
          "name": "ZoCar Payment",
          "usage": "single_use",
          "fixed_amount": true,
          "payment_amount":  amount * 100,
          // "payment_amount": 100,
          "description": "",
          "notes": {
            "ride_id": rideId,
            "payment_type": "qr_payment",
          },
        }),
      );

      final Map<String, dynamic> responseBody = json.safeDecode(response.body);
      final String imageUrl = responseBody['image_url']?.toString() ?? "";

      if ((response.statusCode == 200 || response.statusCode == 201) && imageUrl.isNotEmpty) {
        return imageUrl;
      }

      ShowToastDialog.showToast(responseBody['error']?.toString() ?? "Unable to generate RazorPay QR");
      return null;
    } catch (e) {
      ShowToastDialog.showToast(e.toString());
      return null;
    } finally {
      ShowToastDialog.closeLoader();
    }
  }


  Future<dynamic> walletDebitAmountRequest(Map<String, dynamic> bodyParams) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      log(bodyParams.toString());
      final response = await http.post(Uri.parse(API.payRequestWallet), headers: API.header, body: jsonEncode(bodyParams));
      log(response.request.toString());
      log(response.body);

      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "Success") {
        ShowToastDialog.closeLoader();
        return responseBody;
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast(responseBody['error']);
      } else {
        ShowToastDialog.closeLoader();
        ShowToastDialog.showToast('Something went wrong. Please try again later');
        throw Exception('Something went wrong.!');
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
    }
    ShowToastDialog.closeLoader();
    return null;
  }


}
