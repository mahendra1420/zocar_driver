import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:get/get.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/model/ride_details_model.dart';
import 'package:zocar_driver/model/ride_model.dart';
import 'package:zocar_driver/model/tax_model.dart';
import 'package:zocar_driver/service/api.dart';
import 'package:zocar_driver/utils/preferences.dart';

class PaymentController extends GetxController {
  @override
  void onInit() {
    getArgument();
    super.onInit();
  }

  RxDouble subTotalAmount = 0.0.obs;
  RxDouble tipAmount = 0.0.obs;
  RxDouble taxAmount = 0.0.obs;
  RxDouble discountAmount = 0.0.obs;
  RxDouble adminCommission = 0.0.obs;
  RxDouble extraKmCharge = 0.0.obs;
  RxDouble extraMinCharge = 0.0.obs;
  RxDouble tollAndParkingCharge = 0.0.obs;

  var data = RideData().obs;
  double safeParse(dynamic value) {
    if (value == null) return 0.0;

    String cleaned = value.toString().trim();

    if (cleaned.isEmpty || cleaned.toLowerCase() == "null") {
      return 0.0;
    }

    // Remove commas if API sends 1,200
    cleaned = cleaned.replaceAll(",", "");

    return double.tryParse(cleaned) ?? 0.0;
  }

  Future<String?> getRideInvoiceUrl(String rideId) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.get(
        Uri.parse("${API.rideInvoice}/$rideId"),
        headers: API.header,
      );
      final Map<String, dynamic> responseBody = json.safeDecode(response.body);
      ShowToastDialog.closeLoader();

      final bool isSuccess = responseBody['status'] == true;
      final String invoiceUrl = responseBody['url']?.toString() ?? "";

      if (response.statusCode == 200 && isSuccess && invoiceUrl.isNotEmpty) {
        return invoiceUrl;
      }

      ShowToastDialog.showToast(
        responseBody['message']?.toString() ??
            responseBody['error']?.toString() ??
            "Unable to download invoice",
      );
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


  getArgument() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      data.value = argumentData["rideData"];

      subTotalAmount.value = safeParse(data.value.montant!);
      extraMinCharge.value = safeParse(data.value.extraMinCharge);
      extraKmCharge.value = safeParse(data.value.extraKmCharge);
      tollAndParkingCharge.value = safeParse(data.value.tollParkingCharge);
      tipAmount.value = data.value.tipAmount != "null" && data.value.tipAmount!.isNotEmpty ? safeParse(data.value.tipAmount.toString()) : 0.0;
      // taxAmount.value = safeParse(data.value.tax!);
      discountAmount.value = data.value.discount != "null" ? safeParse(data.value.discount!) : 0.0;
      taxAmount.value = 0.0;
      for (var i = 0; i < data.value.taxModel!.length; i++) {
        if (data.value.taxModel![i].statut == 'yes') {
          if (data.value.taxModel![i].type == "Fixed") {
            taxAmount.value += safeParse(data.value.taxModel![i].value.toString());
          } else {
            taxAmount.value += ((subTotalAmount.value - discountAmount.value) * safeParse(data.value.taxModel![i].value!.toString())) / 100;
          }
        }
      }
    }
    if (data.value.paymentStatus == "yes" &&
        data.value.id != null &&
        data.value.id.toString().isNotEmpty) {
      print("data.value.id.toString().isNotEmpty ---->1 ${data.value.id.toString().isNotEmpty}");
      getRideDetailsData(data.value.id.toString());
      adminCommission.value = safeParse(data.value.adminCommission.toString());
    } else {
      adminCommission.value = (Preferences.getString(Preferences.admincommissiontype).toString() == 'Percentage')
          ? ((subTotalAmount.value - discountAmount.value) * safeParse(Preferences.getString(Preferences.admincommission).toString())) / 100
          : safeParse(Preferences.getString(Preferences.admincommission).toString());
    }

    update();
  }

  Future<dynamic> getRideDetailsData(String id) async {
    try {
      final response = await http.get(Uri.parse("${API.rideDetails}?ride_id=$id"), headers: API.header);
      log(response.body);

      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        RideDetailsModel parcelDetailsModel = RideDetailsModel.fromJson(responseBody);

        subTotalAmount.value = safeParse(parcelDetailsModel.rideDetailsdata!.montant.toString());
        tipAmount.value = safeParse(parcelDetailsModel.rideDetailsdata!.tipAmount.toString());
        discountAmount.value = safeParse(parcelDetailsModel.rideDetailsdata!.discount.toString());
        taxAmount.value = 0.0;
        for (var i = 0; i < parcelDetailsModel.rideDetailsdata!.taxModel!.length; i++) {
          if (parcelDetailsModel.rideDetailsdata!.taxModel![i].statut! == 'yes') {
            if (parcelDetailsModel.rideDetailsdata!.taxModel![i].type == "Fixed") {
              taxAmount.value += safeParse(parcelDetailsModel.rideDetailsdata!.taxModel![i].value.toString());
            } else {
              taxAmount.value += ((subTotalAmount.value - discountAmount.value) * safeParse(parcelDetailsModel.rideDetailsdata!.taxModel![i].value!.toString())) / 100;
            }
          }
        }
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
      } else {
        ShowToastDialog.showToast('Something want wrong. Please try again later');
        throw Exception('Failed to load album');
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
        tax = safeParse(taxModel.value.toString());
      } else {
        tax = ((subTotalAmount.value - discountAmount.value) * safeParse(taxModel.value!.toString())) / 100;
      }
    }
    return tax;
  }

  double getTotalAmount() {
    // if (Constant.taxType == "Percentage") {
    //   taxAmount.value =
    //       Constant.taxValue != null && Constant.taxValue.toString() != "0"
    //           ? (subTotalAmount.value - discountAmount.value) *
    //               safeParse(Constant.taxValue.toString()) /
    //               100
    //           : 0.0;
    // } else {
    //   taxAmount.value = Constant.taxValue.toString() != "0"
    //       ? safeParse(Constant.taxValue.toString())
    //       : 0.0;
    // }
    // if (paymentSettingModel.value.tax!.taxType == "percentage") {
    //   taxAmount.value = paymentSettingModel.value.tax!.taxAmount != null
    //       ? (subTotalAmount.value - discountAmount.value) *
    //           safeParse(
    //               paymentSettingModel.value.tax!.taxAmount.toString()) /
    //           100
    //       : 0.0;
    // } else {
    //   taxAmount.value = paymentSettingModel.value.tax!.taxAmount != null
    //       ? safeParse(paymentSettingModel.value.tax!.taxAmount.toString())
    //       : 0.0;
    // }

    return (subTotalAmount.value - discountAmount.value) + tipAmount.value + taxAmount.value ;
    // return (subTotalAmount.value - discountAmount.value) + tipAmount.value + taxAmount.value + extraKmCharge.value + extraMinCharge.value + tollAndParkingCharge.value ;
  }
}
