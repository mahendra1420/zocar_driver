import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/controller/payment_controller.dart';
import 'package:zocar_driver/helpers/is_empty_or_null_exxt.dart';
import 'package:zocar_driver/helpers/size_ext.dart';
import 'package:zocar_driver/model/tax_model.dart';
import 'package:zocar_driver/page/chats_screen/conversation_screen.dart';
import 'package:zocar_driver/themes/constant_colors.dart';
import 'package:zocar_driver/widget/star_rating.dart';

import '../../constant/show_toast_dialog.dart';
import '../../helpers/url_launcher_helper.dart';
import '../../model/ride_model.dart';
import '../../service/api.dart';
import '../../themes/button_them.dart';

class RideDetailsScreen extends StatelessWidget {
  const RideDetailsScreen({super.key});

  Future<void> _downloadInvoice(String rideId) async {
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
        final isLaunched = await UrlLauncher.launchNetworkUrl(invoiceUrl);
        if (!isLaunched) {
          ShowToastDialog.showToast("Unable to download invoice");
        }
        return;
      }

      ShowToastDialog.showToast(
        responseBody['message']?.toString() ??
            responseBody['error']?.toString() ??
            "Unable to download invoice",
      );
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Unable to download invoice");
    }
  }

  @override
  Widget build(BuildContext context) {

    return GetX<PaymentController>(
      init: PaymentController(),
      builder: (controller) {
        final data = controller.data.value;
        final isPaid = data.paymentStatus?.toString().trim().toLowerCase() == "yes";
        final showInvoiceDownload = isPaid;
        return Scaffold(
          backgroundColor: ConstantColors.background,
          appBar: AppBar(
              backgroundColor: ConstantColors.background,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              toolbarHeight: kToolbarHeight + 10,
              title: Column(
                children: [Image.asset(kImgZocar, width: 30.w), Text("Ride Details".tr, style: TextStyle(fontSize: 12, height: 1, color: Colors.grey.shade800))],
              ),
              leading: Padding(
                padding: const EdgeInsets.all(8.0),
                child: GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.black,
                        ),
                      )),
                ),
              )),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                // Route Card - Enhanced
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Positioned(
                              top: 20,
                              left: 15,
                              bottom: 30,
                              child: Row(
                                children: [
                                  Container(
                                    width: 2,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          ConstantColors.yellow.withOpacity(0.3),
                                          Colors.grey.withOpacity(0.3),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(children: [
                              // Pickup Location
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Column(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: ConstantColors.yellow.withOpacityLike(0.1),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Image.asset(
                                            "assets/icons/location.png",
                                            height: 20,
                                            color: ConstantColors.yellow,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Pickup Location".tr,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            data.departName.toString(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Stops
                              if (data.stops != null && data.stops!.isNotEmpty)
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: data.stops!.length,
                                  itemBuilder: (context, int index) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[100],
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(
                                                color: Colors.grey[300]!,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: Center(
                                              child: Text(
                                                String.fromCharCode(index + 65),
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.grey[700],
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Stop ${String.fromCharCode(index + 65)}",
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey[600],
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  data.stops![index].location.toString(),
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                    height: 1.3,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),

                              // Vertical Line before destination
                              // if (data.stops != null && data.stops!.isNotEmpty)
                              //   Padding(
                              //     padding: const EdgeInsets.only(left: 18, bottom: 8),
                              //     child: Row(
                              //       children: [
                              //         Container(
                              //           width: 2,
                              //           height: 20,
                              //           decoration: BoxDecoration(
                              //             gradient: LinearGradient(
                              //               begin: Alignment.topCenter,
                              //               end: Alignment.bottomCenter,
                              //               colors: [
                              //                 Colors.grey.withOpacityLike(0.3),
                              //                 ConstantColors.primary.withOpacityLike(0.3),
                              //               ],
                              //             ),
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //   ),

                              // Destination
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: ConstantColors.primary.withOpacityLike(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Image.asset(
                                      "assets/icons/round.png",
                                      height: 18,
                                      color: ConstantColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Destination".tr,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          data.destinationName.toString(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            height: 1.3,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ]),
                          ],
                        ),
                        const SizedBox(height: 10),

                        Divider(color: Colors.grey.shade100),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: ConstantColors.primary.withOpacityLike(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Image.asset(
                                "assets/icons/time.png",
                                height: 18,
                                color: ConstantColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Date & Time".tr,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    data.dateRetour.toString() + " " + data.heureRetour.toString(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Divider(color: Colors.grey.shade100),

                        // if(data.advancePaymentStatus != null)
                        // _buildAdvancePaymentInfo(data),
                        // Trip Stats - Enhanced Grid
                        Hero(
                          tag: 'stats_${data.id}',
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        icon: 'assets/icons/car.png',
                                        label: 'Vehicle'.tr,
                                        value: data.vehicleTypeName.toString(),
                                        color: ConstantColors.yellow,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: _buildStatCard(
                                        icon: null,
                                        iconText: Constant.currency.toString(),
                                        label: 'Fare'.tr,
                                        // value: Constant().amountShow(
                                        //   amount: (data.statut == "completed")
                                        //       ? (num.parse(data.advancePayment.toString()) + num.parse(controller.getTotalAmount().toString())).toString()
                                        //       : data.farePrice,
                                        // ),
                                        value: Constant().amountShow(
                                          amount: (
                                              data.statut == "completed"
                                                  ? ((num.tryParse(data.remainingPayment.toString()) ?? 0) +
                                                  (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                                  : (data.statut == "confirmed" && data.advancePaymentStatus == 0)
                                                  ? ((num.tryParse(data.remainingPayment?.toString() ?? '0') ?? 0) -
                                                  (num.tryParse(data.advancePayment?.toString() ?? '0') ?? 0) +
                                                  (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                                  : (data.statut == "confirmed" && data.advancePaymentStatus == 1)
                                                  ? ((num.tryParse(data.remainingPayment.toString()) ?? 0) +
                                                  (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                                  : ((num.tryParse(data.remainingPayment?.toString() ?? '0') ?? 0) +
                                                  (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                          ).toString(),
                                        ),
                                        color: ConstantColors.yellow,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        icon: 'assets/icons/ic_distance.png',
                                        label: 'Distance'.tr,
                                        value: "${double.parse(data.distance.toString()).toStringAsFixed(int.parse(Constant.decimal!))} ${data.distanceUnit}",
                                        color: ConstantColors.yellow,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: _buildStatCard(
                                        icon: 'assets/icons/time.png',
                                        label: 'Duration'.tr,
                                        value: data.duree.toString(),
                                        color: ConstantColors.yellow,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Driver Info - Enhanced
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.grey[50]!,
                                Colors.white,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.grey[200]!,
                              width: 1,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: ConstantColors.primary,
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: ConstantColors.primary.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: data.photoPath.isEmptyOrNull
                                      ? Image.asset(
                                          "assets/images/appIcon.png",
                                          height: 70,
                                          width: 70,
                                          fit: BoxFit.cover,
                                        )
                                      : CachedNetworkImage(
                                          imageUrl: data!.photoPath.toString(),
                                          height: 70,
                                          width: 70,
                                          fit: BoxFit.cover,
                                          errorWidget: (context, url, error) => Image.asset("assets/images/appIcon.png"),
                                        ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "${data.prenom.toString()} ${data.nom.toString()}",
                                      style: const TextStyle(
                                        color: Colors.black87,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    StarRating(
                                      size: 16,
                                      rating: data.moyenne != "null" ? double.parse(data.moyenne.toString()) : 0.0,
                                      color: ConstantColors.yellow,
                                    ),
                                  ],
                                ),
                              ),
                              if (data.isShowContact)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildActionButton(
                                          icon: 'assets/icons/chat_icon.png',
                                          onTap: () {
                                            Get.to(ConversationScreen(), arguments: {
                                              'receiverId': int.parse(data.idConducteur.toString()),
                                              'orderId': int.parse(data.id.toString()),
                                              'receiverName': "${data.prenomConducteur} ${data.nomConducteur}",
                                              'receiverPhoto': data.photoPath
                                            });
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _buildActionButton(
                                          icon: 'assets/icons/call_icon.png',
                                          onTap: () {
                                            Constant.makePhoneCall(data.driverPhone.toString());
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      data.dateRetour.toString(),
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Payment Breakdown - Enhanced
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Payment Breakdown".tr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _buildPaymentRow(
                          label: "Sub Total".tr,
                          value: Constant().amountShow(
                            amount: ((num.tryParse(data.remainingPayment?.toString() ?? '0') ?? 0) +
                                (num.tryParse(data.discount?.toString() ?? '0') ?? 0) -
                                (num.tryParse(data.extraKmCharge?.toString() ?? '0') ?? 0) -
                                (num.tryParse(data.extraMinCharge?.toString() ?? '0') ?? 0) -
                                (num.tryParse(data.tollParkingCharge?.toString() ?? '0') ?? 0))
                                .toString(),
                          ),
                          isSubdued: true,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(color: Colors.grey[200], height: 1),
                        ),


                        _buildPaymentRow(
                          label: "Discount".tr,
                          value: "(-${Constant().amountShow(amount: controller.discountAmount.value.toString())})",
                          valueColor: Colors.green[600]!,
                          isSubdued: true,
                        ),

                        controller.discountAmount.value != 0 ? _buildPaymentRow(
                          label: "Discount credited to your wallet".tr,
                          value: "",
                          valueColor: Colors.green[600]!,
                          isSubdued: true,
                        ) : SizedBox.shrink(),

                        // Padding(
                        //   padding: const EdgeInsets.symmetric(vertical: 12),
                        //   child: Divider(color: Colors.grey[200], height: 1),
                        // ),
                        //
                        // _buildPaymentRow(
                        //   label: "Advance Paid".tr,
                        //   value: Constant().amountShow(amount: data.extraAdvanceAmountTakenByDriver.toString()),
                        //   isSubdued: true,
                        // ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(color: Colors.grey[200], height: 1),
                        ),

                        // if (data.advancePayment.toString() != "0")
                        //   _buildPaymentRow(
                        //     label: "Advance Amount".tr,
                        //     value: Constant().amountShow(amount: data.advancePayment.toString()),
                        //     isSubdued: true,
                        //   ),
                        if (data.extraKmCharge.toString() != "0.00")
                          _buildPaymentRow(
                            label: "Extra Distance Charge".tr,
                            value: Constant().amountShow(amount: data.extraKmCharge.toString()),
                            isSubdued: true,
                          ),
                        if (data.extraMinCharge.toString() != "0.00")
                          _buildPaymentRow(
                            label: "Extra Time Charge".tr,
                            value: Constant().amountShow(amount: data.extraMinCharge.toString()),
                            isSubdued: true,
                          ),
                        if (data.tollParkingCharge.toString() != "0.00"  )
                          _buildPaymentRow(
                            label: "Toll & Parking".tr,
                            value: Constant().amountShow(amount: data.tollParkingCharge.toString()),
                            isSubdued: true,
                          ),
                        if (data.adminCommission.toString() != "0.00")
                          _buildPaymentRow(
                            label: "Admin Commission".tr,
                            value: Constant().amountShow(amount: data.adminCommission.toString()),
                            isSubdued: true,
                          ),
                        // if (data.taxAmount.toString() != "0.00")
                        //   _buildPaymentRow(
                        //     label: "Tax Amount".tr,
                        //     value: Constant().amountShow(amount: data.taxAmount.toString()),
                        //     isSubdued: true,
                        //   ),
                        // _buildPaymentRow(
                        //   label: "Sub Total".tr,
                        //   value: Constant().amountShow(amount: data.farePrice),
                        //   isSubdued: true,
                        // ),
                        //
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(vertical: 12),
                        //   child: Divider(color: Colors.grey[200], height: 1),
                        // ),


                        // if (((data.paymentStatus == "yes" ? data.taxModel : Constant.taxList) as List).isNotEmpty)
                        //   Padding(
                        //     padding: const EdgeInsets.symmetric(vertical: 12),
                        //     child: Divider(color: Colors.grey[200], height: 1),
                        //   ),
                        //
                        // // Taxes
                        // ListView.builder(
                        //   itemCount: data.paymentStatus == "yes" ? data.taxModel?.length ?? 0 : Constant.taxList.length,
                        //   shrinkWrap: true,
                        //   padding: EdgeInsets.zero,
                        //   physics: const NeverScrollableScrollPhysics(),
                        //   itemBuilder: (context, index) {
                        //     TaxModel taxModel = data.paymentStatus == "yes" ? data.taxModel![index] : Constant.taxList[index];
                        //     final calculatedTax = controller.calculateTax(taxModel: taxModel);
                        //
                        //     return Column(
                        //       children: [
                        //         _buildPaymentRow(
                        //           label: '${taxModel.libelle.toString()} (${taxModel.type == "Fixed" ? Constant().amountShow(amount: taxModel.value) : "${taxModel.value}%"})',
                        //           value: Constant().amountShow(amount: calculatedTax.toString()),
                        //           isSubdued: true,
                        //         ),
                        //         if (index < (data.paymentStatus == "yes" ? (data.taxModel?.length ?? 0) - 1 : Constant.taxList.length - 1))
                        //           Padding(
                        //             padding: const EdgeInsets.symmetric(vertical: 12),
                        //             child: Divider(color: Colors.grey[200], height: 1),
                        //           ),
                        //       ],
                        //     );
                        //   },
                        // ),

                        if (controller.tipAmount.value != 0) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Divider(color: Colors.grey[200], height: 1),
                          ),
                          _buildPaymentRow(
                            label: "Driver Tip".tr,
                            value: Constant().amountShow(amount: controller.tipAmount.value.toString()),
                            isSubdued: true,
                          ),
                        ],

                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Divider(color: Colors.grey[300], thickness: 2, height: 1),
                        ),

                        // Total
                        // _buildPaymentRow(
                        //   label: "Total Amount".tr,
                        //   value: Constant().amountShow(
                        //     amount: (controller.getTotalAmount() +  ((data.statut == "completed") ? data.advancePayment : 0)).toString(),
                        //   ),
                        //   isBold: true,
                        //   valueColor: ConstantColors.primary,
                        // ),

                        // Total
                        _buildPaymentRow(
                          label: "Total Amount".tr,
                          value: Constant().amountShow(
                            amount: data.remainingPayment.toString()
                          ),
                          isBold: true,
                          valueColor: ConstantColors.primary,
                        ),
                        if (data.extraAdvanceAmountTakenByDriver.toString() != "0" && data.advancePayment.toString() != "0")
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(color: Colors.grey[200], height: 1),
                        ),
                        if (data.extraAdvanceAmountTakenByDriver.toString() != "0")

                        _buildPaymentRow(
                          valueColor: Colors.red,
                          label: "Advance Amount Taken By Driver".tr,
                          value: "-${Constant().amountShow(amount: data.extraAdvanceAmountTakenByDriver.toString())}",
                          isSubdued: true,
                        ),



                        // if (data.advancePayment.toString() != "0")
                        // SizedBox(height: 8,),
                        //
                        // if (data.advancePayment.toString() != "0")
                        //   _buildPaymentRow(
                        //     valueColor: Colors.red,
                        //     label: "Advance Amount".tr,
                        //     value: "-${Constant().amountShow(amount: data.advancePayment.toString())}",
                        //     isSubdued: true,
                        //   ),

                      ],
                    ),
                  ),
                ),

                const SizedBox(
                  height: 10,
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Admin commission".tr,
                              style: TextStyle(letterSpacing: 1.0, color: ConstantColors.subTitleTextColor, fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            "(-${Constant().amountShow(amount: controller.adminCommission.value.toString())})",
                            style: const TextStyle(letterSpacing: 1.0, color: Colors.red, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        "Note : Admin commission will be debited from your wallet balance. \nAdmin commission will apply on trip Amount minus Discount(If applicable).".tr,
                        style: const TextStyle(color: Colors.red),
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
          // bottomNavigationBar: data.paymentStatus == "yes" ?
          // Container(
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     boxShadow: [
          //       BoxShadow(
          //         color: Colors.black.withOpacity(0.08),
          //         blurRadius: 20,
          //         offset: const Offset(0, -4),
          //       ),
          //     ],
          //   ),
          //   child: SafeArea(
          //     child: Padding(
          //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          //       child: Row(
          //         children: [
          //
          //             Expanded(
          //               child: ButtonThem.buildBorderButton(
          //                 context,
          //                 title: "Download Invoice".tr,
          //                 btnWidthRatio: 0.8,
          //                 btnHeight: 45,
          //                 txtSize: 14,
          //                 btnColor: Colors.white,
          //                 txtColor: ConstantColors.primary,
          //                 btnBorderColor: ConstantColors.primary,
          //                 onPress: () async {
          //                   await _downloadInvoice(data.id.toString());
          //                 },
          //               ),
          //             ),
          //           if (showInvoiceDownload && isPaid) const SizedBox(width: 12),
          //           // Expanded(
          //           //   child: ButtonThem.buildButton(
          //           //     context,
          //           //     btnHeight: 45,
          //           //     title: data.paymentStatus == "yes" ? "Paid".tr : "Pay Now".tr,
          //           //     btnColor: data.paymentStatus == "yes" ? Colors.green : ConstantColors.primary,
          //           //     txtColor: Colors.white,
          //           //     onPress: () {
          //           //       if (data.paymentStatus == "yes") {
          //           //         // Already paid
          //           //       } else {
          //           //         Get.to(PaymentSelectionScreen(), arguments: {
          //           //           "rideData": data,
          //           //         });
          //           //       }
          //           //     },
          //           //   ),
          //           // ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ) : SizedBox.shrink(),
          // bottomNavigationBar: Container(
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     boxShadow: [
          //       BoxShadow(
          //         color: Colors.black.withOpacity(0.08),
          //         blurRadius: 20,
          //         offset: const Offset(0, -4),
          //       ),
          //     ],
          //   ),
          //   child: SafeArea(
          //     child: Padding(
          //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          //       child: Row(
          //         children: [
          //           Expanded(
          //             child: ButtonThem.buildButton(
          //               context,
          //               btnHeight: 40,
          //               title: data.paymentStatus == "yes" ? "Paid".tr : "Pay Now".tr,
          //               btnColor: data.paymentStatus == "yes" ? Colors.green : ConstantColors.primary,
          //               txtColor: Colors.white,
          //               onPress: () {
          //                 if (data.paymentStatus == "yes") {
          //                   // Already paid
          //                 } else {}
          //               },
          //             ),
          //           ),
          //           if (data.paymentStatus == "yes")
          //             Expanded(
          //               child: Padding(
          //                 padding: const EdgeInsets.only(left: 12),
          //                 child: ButtonThem.buildBorderButton(
          //                   context,
          //                   title: (data.noteId == null) ? 'Add Review'.tr : "Review Added",
          //                   btnWidthRatio: 0.8,
          //                   btnHeight: 40,
          //                   txtSize: 14,
          //                   btnColor: Colors.white,
          //                   txtColor: (data.noteId == null) ? ConstantColors.primary : Colors.grey,
          //                   btnBorderColor: (data.noteId == null) ? ConstantColors.primary : Colors.grey,
          //                   onPress: () async {
          //                     if (data.noteId != null) {
          //                       ShowToastDialog.showToast("Review already added.!");
          //                       return;
          //                     }
          //                     Get.to(const AddReviewScreen(fromDetails: true), arguments: {
          //                       'rideData': data,
          //                     });
          //                   },
          //                 ),
          //               ),
          //             ),
          //         ],
          //       ),
          //     ),
          //   ),
          // ),
        );
      },
    );
  }

  Widget _buildStatCard({
    String? icon,
    String? iconText,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      constraints: BoxConstraints(minHeight: 100),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      child: Column(
        children: [
          if (icon != null)
            Image.asset(
              icon,
              height: 22,
              width: 22,
              color: color,
            )
          else if (iconText != null)
            Text(
              iconText,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Image.asset(
          icon,
          height: 20,
          width: 20,
        ),
      ),
    );
  }

  Widget _buildPaymentRow({
    required String label,
    required String value,
    bool isSubdued = false,
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                letterSpacing: 0,
                color: isSubdued ? Colors.grey[600] : Colors.black87,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                fontSize: isBold ? 16 : 14,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              letterSpacing: 0,
              color: valueColor ?? (isSubdued ? Colors.black87 : Colors.black),
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
              fontSize: isBold ? 18 : 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancePaymentInfo(RideData data) {
    if (data.advancePayment == null || data.advancePayment == 0) {
      return const SizedBox();
    }

    final bool isPaid = data.advancePaymentStatus == 1;

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isPaid
            ? Colors.green.withOpacity(0.05)
            : Colors.orange.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPaid
              ? Colors.green.withOpacity(0.3)
              : Colors.orange.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isPaid ? Icons.check_circle : Icons.pending,
            color: isPaid ? Colors.green : Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 8),

          /// TEXT PART
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Advance Payment",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${Constant.currency}${data.advancePayment} • ${isPaid ? "Paid" : "Pending"}",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isPaid ? Colors.green[700] : Colors.orange[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


}

//
// class RideDetailsScreen extends StatefulWidget {
//   const RideDetailsScreen({super.key});
//
//   @override
//   State<RideDetailsScreen> createState() => _RideDetailsScreenState();
// }
//
// class _RideDetailsScreenState extends State<RideDetailsScreen> {
//   @override
//   Widget build(BuildContext context) {
//     return GetX<PaymentController>(
//         init: PaymentController(),
//         builder: (controller) {
//           return Scaffold(
//             backgroundColor: ConstantColors.background,
//             appBar: AppBar(
//                 backgroundColor: ConstantColors.background,
//                 elevation: 0,
//                 scrolledUnderElevation: 0,
//                 centerTitle: true,
//                 title:  Column(
//                   children: [Image.asset(kImgZocar, height: kToolbarHeight), Text("Ride Details".tr, style: TextStyle(fontSize: 12, height: 1, color: Colors.grey.shade800))],
//                 ),
//                 leading: Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: GestureDetector(
//                     onTap: () {
//                       Get.back();
//                     },
//                     child: Container(
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(30),
//                           color: Colors.white,
//                           boxShadow: <BoxShadow>[
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.3),
//                               blurRadius: 10,
//                               offset: const Offset(0, 2),
//                             ),
//                           ],
//                         ),
//                         child: const Padding(
//                           padding: EdgeInsets.only(right: 4),
//                           child: Icon(
//                             Icons.arrow_back_ios_rounded,
//                             color: Colors.black,
//                           ),
//                         )),
//                   ),
//                 )),
//             body: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//               child: SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     Container(
//                       decoration: const BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.all(Radius.circular(15.0)),
//                       ),
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12),
//                         child: Column(
//                           children: [
//                             Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Column(
//                                   children: [
//                                     Image.asset(
//                                       "assets/icons/location.png",
//                                       height: 20,
//                                     ),
//                                     Image.asset(
//                                       "assets/icons/line.png",
//                                       height: 30,
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(
//                                   width: 5,
//                                 ),
//                                 Expanded(
//                                   child: Text(
//                                     controller.data.value.departName.toString(),
//                                     maxLines: 2,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const Divider(),
//                             ListView.builder(
//                                 shrinkWrap: true,
//                                 physics: const NeverScrollableScrollPhysics(),
//                                 itemCount: controller.data.value.stops!.length,
//                                 itemBuilder: (context, int index) {
//                                   return Row(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Column(
//                                         children: [
//                                           Text(
//                                             String.fromCharCode(index + 65),
//                                             style: const TextStyle(
//                                               fontSize: 16,
//                                             ),
//                                           ),
//                                           Image.asset(
//                                             "assets/icons/line.png",
//                                             height: 30,
//                                             color: ConstantColors.hintTextColor,
//                                           ),
//                                         ],
//                                       ),
//                                       const SizedBox(
//                                         width: 5,
//                                       ),
//                                       Expanded(
//                                         child: Column(
//                                           crossAxisAlignment: CrossAxisAlignment.start,
//                                           children: [
//                                             Text(
//                                               controller.data.value.stops![index].location.toString(),
//                                               maxLines: 2,
//                                               overflow: TextOverflow.ellipsis,
//                                             ),
//                                             const Divider(),
//                                           ],
//                                         ),
//                                       ),
//                                     ],
//                                   );
//                                 }),
//                             Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               mainAxisAlignment: MainAxisAlignment.start,
//                               children: [
//                                 Image.asset(
//                                   "assets/icons/round.png",
//                                   height: 18,
//                                 ),
//                                 const SizedBox(
//                                   width: 5,
//                                 ),
//                                 Expanded(
//                                   child: Text(
//                                     controller.data.value.destinationName.toString(),
//                                     maxLines: 2,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             // Row(
//                             //   children: [
//                             //     Image.asset(
//                             //       "assets/icons/ic_pic_drop_location.png",
//                             //       height: 60,
//                             //     ),
//                             //     Expanded(
//                             //       child: Padding(
//                             //         padding: const EdgeInsets.symmetric(
//                             //             horizontal: 10),
//                             //         child: Column(
//                             //           crossAxisAlignment:
//                             //               CrossAxisAlignment.start,
//                             //           children: [
//                             //             Text(
//                             //                 controller.data.value.departName
//                             //                     .toString(),
//                             //                 maxLines: 1,
//                             //                 overflow: TextOverflow.ellipsis),
//                             //             const Divider(),
//                             //             Text(
//                             //                 controller.data.value.destinationName
//                             //                     .toString(),
//                             //                 maxLines: 1,
//                             //                 overflow: TextOverflow.ellipsis),
//                             //           ],
//                             //         ),
//                             //       ),
//                             //     ),
//                             //     Text(
//                             //       "completed".tr,
//                             //       style: TextStyle(color: ConstantColors.primary),
//                             //     )
//                             //   ],
//                             // ),
//
//                             if (controller.data.value.type == "outstation_ride")
//                               Builder(builder: (context) {
//                                 DateTime combined = DateTime.parse("${controller.data.value.return_date} ${controller.data.value.return_hour}");
//
//                                 String formatted = DateFormat("dd-MM-yyyy, hh:mm a").format(combined);
//                                 return Padding(
//                                   padding: const EdgeInsets.only(top: 10),
//                                   child: Row(
//                                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       if (controller.data.value.statutRound == "yes") Text("Round Trip") else Text("Outstation Ride"),
//                                       if (controller.data.value.statutRound == "yes") Text("Till ${formatted}") else Text("One way trip")
//                                     ],
//                                   ),
//                                 );
//                               }),
//
//                             Padding(
//                               padding: const EdgeInsets.only(top: 10),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(8.0),
//                                 child: Column(
//                                   children: [
//                                     Row(
//                                       crossAxisAlignment: CrossAxisAlignment.center,
//                                       children: [
//                                         Expanded(
//                                           child: Padding(
//                                             padding: const EdgeInsets.only(left: 5.0),
//                                             child: Container(
//                                               decoration: BoxDecoration(
//                                                   border: Border.all(
//                                                     color: Colors.black12,
//                                                   ),
//                                                   borderRadius: const BorderRadius.all(Radius.circular(10))),
//                                               child: Padding(
//                                                 padding: const EdgeInsets.symmetric(vertical: 20),
//                                                 child: Column(
//                                                   children: [
//                                                     Image.asset(
//                                                       'assets/icons/car.png',
//                                                       height: 22,
//                                                       width: 22,
//                                                       color: ConstantColors.yellow,
//                                                     ),
//                                                     Padding(
//                                                       padding: const EdgeInsets.only(top: 8.0),
//                                                       child: Text(" ${controller.data.value.vehicleTypeName.toString()}",
//                                                           //DateFormat('\$ KK:mm a, dd MMM yyyy').format(date),
//                                                           style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black54,),),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                         Expanded(
//                                           child: Padding(
//                                             padding: const EdgeInsets.only(left: 5.0),
//                                             child: Container(
//                                               decoration: BoxDecoration(
//                                                   border: Border.all(
//                                                     color: Colors.black12,
//                                                   ),
//                                                   borderRadius: const BorderRadius.all(Radius.circular(10))),
//                                               child: Padding(
//                                                 padding: const EdgeInsets.symmetric(vertical: 20),
//                                                 child: Column(
//                                                   children: [
//                                                     Text(
//                                                       Constant.currency.toString(),
//                                                       style: TextStyle(
//                                                         color: ConstantColors.yellow,
//                                                         fontWeight: FontWeight.bold,
//                                                         fontSize: 20,
//                                                       ),
//                                                     ),
//                                                     // Image.asset(
//                                                     //   'assets/icons/price.png',
//                                                     //   height: 22,
//                                                     //   width: 22,
//                                                     //   color: ConstantColors.yellow,
//                                                     // ),
//                                                     Text(
//                                                       Constant().amountShow(
//                                                           amount: (controller.data.value.statut == "completed")
//                                                               ? ((num.tryParse(controller.data.value.advancePayment.toString()) ?? 0) +
//                                                                       (num.tryParse(controller.getTotalAmount().toString()) ?? 0))
//                                                                   .toString()
//                                                               : controller.data.value.montant!.toString()),
//                                                       style: const TextStyle(
//                                                         fontWeight: FontWeight.w800,
//                                                         color: Colors.black54,
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     Row(
//                                       crossAxisAlignment: CrossAxisAlignment.center,
//                                       children: [
//                                         Expanded(
//                                           child: Padding(
//                                             padding: const EdgeInsets.only(left: 5.0),
//                                             child: Container(
//                                               decoration: BoxDecoration(
//                                                   border: Border.all(
//                                                     color: Colors.black12,
//                                                   ),
//                                                   borderRadius: const BorderRadius.all(Radius.circular(10))),
//                                               child: Padding(
//                                                 padding: const EdgeInsets.symmetric(vertical: 20),
//                                                 child: Column(
//                                                   children: [
//                                                     Image.asset(
//                                                       'assets/icons/ic_distance.png',
//                                                       height: 22,
//                                                       width: 22,
//                                                       color: ConstantColors.yellow,
//                                                     ),
//                                                     Padding(
//                                                       padding: const EdgeInsets.only(top: 8.0),
//                                                       child: Text(
//                                                           "${double.parse(controller.data.value.distance.toString()).toStringAsFixed(int.parse(Constant.decimal!))} ${controller.data.value.distanceUnit}",
//                                                           //DateFormat('\$ KK:mm a, dd MMM yyyy').format(date),
//                                                           style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black54)),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                         Expanded(
//                                           child: Padding(
//                                             padding: const EdgeInsets.only(left: 5.0),
//                                             child: Container(
//                                               decoration: BoxDecoration(
//                                                   border: Border.all(
//                                                     color: Colors.black12,
//                                                   ),
//                                                   borderRadius: const BorderRadius.all(Radius.circular(10))),
//                                               child: Padding(
//                                                 padding: const EdgeInsets.symmetric(vertical: 20),
//                                                 child: Column(
//                                                   children: [
//                                                     Image.asset(
//                                                       'assets/icons/time.png',
//                                                       height: 22,
//                                                       width: 22,
//                                                       color: ConstantColors.yellow,
//                                                     ),
//                                                     Padding(
//                                                       padding: const EdgeInsets.only(top: 8.0),
//                                                       child: Text(controller.data.value.duree.toString(),
//                                                           //DateFormat('\$ KK:mm a, dd MMM yyyy').format(date),
//                                                           style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.black54)),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             Padding(
//                               padding: const EdgeInsets.only(top: 10),
//                               child: Row(
//                                 children: [
//                                   ClipRRect(
//                                     borderRadius: BorderRadius.circular(10),
//                                     child: controller.data.value.photoPath == null ? Image.asset("assets/images/appIcon.png",  height: 80,
//                                         width: 80,
//                                         fit: BoxFit.cover ) : CachedNetworkImage(
//                                       imageUrl: controller.data.value.photoPath.toString(),
//                                       height: 80,
//                                       width: 80,
//                                       fit: BoxFit.cover,
//                                       placeholder: (context, url) => Constant.loader(),
//                                       errorWidget: (context, url, error) => Image.asset('assets/images/appIcon.png'),
//                                     ),
//                                   ),
//                                   Expanded(
//                                     child: Padding(
//                                       padding: const EdgeInsets.only(left: 8.0),
//                                       child: controller.data.value.rideType! == 'driver' && controller.data.value.existingUserId.toString() == "null"
//                                           ? Column(
//                                               crossAxisAlignment: CrossAxisAlignment.start,
//                                               children: [
//                                                 Text('${controller.data.value.userInfo!.name}', style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
//                                                 Text('${controller.data.value.userInfo!.email}', style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w400)),
//                                               ],
//                                             )
//                                           : Column(
//                                               crossAxisAlignment: CrossAxisAlignment.start,
//                                               children: [
//                                                 Text("${controller.data.value.prenom.toString()} ${controller.data.value.nom.toString()}",
//                                                     style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
//                                                 StarRating(
//                                                     size: 18,
//                                                     rating: controller.data.value.moyenneDriver != "null" ? double.parse(controller.data.value.moyenneDriver.toString()) : 0.0,
//                                                     color: ConstantColors.yellow),
//                                               ],
//                                             ),
//                                     ),
//                                   ),
//                                   Column(
//                                     crossAxisAlignment: CrossAxisAlignment.end,
//                                     children: [
//                                       Row(
//                                         children: [
//                                           if (controller.data.value.existingUserId.toString() != "null")
//                                             InkWell(
//                                                 onTap: () {
//                                                   Get.to(ConversationScreen(), arguments: {
//                                                     'receiverId': int.parse(controller.data.value.idUserApp.toString()),
//                                                     'orderId': int.parse(controller.data.value.id.toString()),
//                                                     'receiverName': "${controller.data.value.prenom} ${controller.data.value.nom}",
//                                                     'receiverPhoto': controller.data.value.photoPath
//                                                   });
//                                                 },
//                                                 child: Image.asset(
//                                                   'assets/icons/chat_icon.png',
//                                                   height: 36,
//                                                   width: 36,
//                                                 )),
//                                           Padding(
//                                             padding: const EdgeInsets.only(left: 10),
//                                             child: InkWell(
//                                                 onTap: () {
//                                                   if (controller.data.value.existingUserId.toString() == "null") {
//                                                     Constant.makePhoneCall(controller.data.value.userInfo!.phone.toString());
//                                                   } else {
//                                                     Constant.makePhoneCall(controller.data.value.phone.toString());
//                                                   }
//                                                 },
//                                                 child: Image.asset(
//                                                   'assets/icons/call_icon.png',
//                                                   height: 36,
//                                                   width: 36,
//                                                 )),
//                                           ),
//                                         ],
//                                       ),
//                                       if (controller.data.value.dateRetour != null)
//                                         Padding(
//                                           padding: const EdgeInsets.only(top: 5.0),
//                                           child: Text(controller.data.value.dateRetour.toString(), style: const TextStyle(color: Colors.black26, fontWeight: FontWeight.w600)),
//                                         ),
//                                     ],
//                                   )
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.only(top: 15.0),
//                       child: Container(
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           boxShadow: <BoxShadow>[
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.3),
//                               blurRadius: 2,
//                               offset: const Offset(2, 2),
//                             ),
//                           ],
//                           borderRadius: const BorderRadius.all(Radius.circular(15.0)),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(15.0),
//                           child: Column(
//                             children: [
//                               Row(
//                                 children: [
//                                   Expanded(
//                                       child: Text(
//                                     "Advance Amount".tr,
//                                     style: TextStyle(letterSpacing: 1.0, color: ConstantColors.subTitleTextColor, fontWeight: FontWeight.w600),
//                                   )),
//                                   Text(Constant().amountShow(amount: controller.data.value.advancePayment.toString()),
//                                       style: TextStyle(letterSpacing: 1.0, color: ConstantColors.titleTextColor, fontWeight: FontWeight.w800)),
//                                 ],
//                               ),
//                               Row(
//                                 children: [
//                                   Expanded(
//                                       child: Text(
//                                     "Sub Total".tr,
//                                     style: TextStyle(letterSpacing: 1.0, color: ConstantColors.subTitleTextColor, fontWeight: FontWeight.w600),
//                                   )),
//                                   Text(Constant().amountShow(amount: controller.data.value.montant!.toString()),
//                                       style: TextStyle(letterSpacing: 1.0, color: ConstantColors.titleTextColor, fontWeight: FontWeight.w800)),
//                                 ],
//                               ),
//                               Padding(
//                                 padding: const EdgeInsets.symmetric(vertical: 3.0),
//                                 child: Divider(
//                                   color: Colors.black.withOpacity(0.40),
//                                 ),
//                               ),
//                               Row(
//                                 children: [
//                                   Expanded(
//                                       child: Text(
//                                     "Discount".tr,
//                                     style: TextStyle(letterSpacing: 1.0, color: ConstantColors.subTitleTextColor, fontWeight: FontWeight.w600),
//                                   )),
//                                   Text("(-${Constant().amountShow(amount: controller.discountAmount.value.toString())})",
//                                       style: const TextStyle(letterSpacing: 1.0, color: Colors.red, fontWeight: FontWeight.w800)),
//                                 ],
//                               ),
//                               Padding(
//                                 padding: const EdgeInsets.symmetric(vertical: 3.0),
//                                 child: Divider(
//                                   color: Colors.black.withOpacity(0.40),
//                                 ),
//                               ),
//
//                               ListView.builder(
//                                 itemCount: controller.data.value.taxModel!.length,
//                                 shrinkWrap: true,
//                                 padding: EdgeInsets.zero,
//                                 physics: const NeverScrollableScrollPhysics(),
//                                 itemBuilder: (context, index) {
//                                   TaxModel taxModel = controller.data.value.taxModel![index];
//                                   return Column(
//                                     children: [
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           Text(
//                                             '${taxModel.libelle.toString()} (${taxModel.type == "Fixed" ? Constant().amountShow(amount: taxModel.value) : "${taxModel.value}%"})',
//                                             style: TextStyle(letterSpacing: 1.0, color: ConstantColors.subTitleTextColor, fontWeight: FontWeight.w600),
//                                           ),
//                                           Text(Constant().amountShow(amount: controller.calculateTax(taxModel: taxModel).toString()),
//                                               style: TextStyle(letterSpacing: 1.0, color: ConstantColors.titleTextColor, fontWeight: FontWeight.w800)),
//                                         ],
//                                       ),
//                                       Padding(
//                                         padding: const EdgeInsets.symmetric(vertical: 3.0),
//                                         child: Divider(
//                                           color: Colors.black.withOpacity(0.40),
//                                         ),
//                                       ),
//                                     ],
//                                   );
//                                 },
//                               ),
//
//                               // Row(
//                               //   children: [
//                               //     Expanded(
//                               //         child: Text(
//                               //       "${Constant.taxName} ${Constant.taxType.toString() == "Percentage" ? "(${Constant.taxValue}%)" : "(${Constant.taxValue})"}",
//                               //       style: TextStyle(
//                               //           letterSpacing: 1.0,
//                               //           color: ConstantColors.subTitleTextColor,
//                               //           fontWeight: FontWeight.w600),
//                               //     )),
//                               //     Text(
//                               //         Constant().amountShow(
//                               //             amount: controller.taxAmount.value
//                               //                 .toString()),
//                               //         style: TextStyle(
//                               //             letterSpacing: 1.0,
//                               //             color: ConstantColors.titleTextColor,
//                               //             fontWeight: FontWeight.w800)),
//                               //   ],
//                               // ),
//
//                               Visibility(
//                                 visible: controller.tipAmount.value == 0 ? false : true,
//                                 child: Column(
//                                   children: [
//                                     Row(
//                                       children: [
//                                         Expanded(
//                                             child: Text(
//                                           "Driver Tip".tr,
//                                           style: TextStyle(letterSpacing: 1.0, color: ConstantColors.subTitleTextColor, fontWeight: FontWeight.w600),
//                                         )),
//                                         Text(Constant().amountShow(amount: controller.tipAmount.value.toString()),
//                                             style: TextStyle(letterSpacing: 1.0, color: ConstantColors.titleTextColor, fontWeight: FontWeight.w800)),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               Padding(
//                                 padding: const EdgeInsets.symmetric(vertical: 3.0),
//                                 child: Divider(
//                                   color: Colors.black.withOpacity(0.40),
//                                 ),
//                               ),
//                               Row(
//                                 children: [
//                                   Expanded(
//                                       child: Text(
//                                     "Total".tr,
//                                     style: TextStyle(letterSpacing: 1.0, color: ConstantColors.titleTextColor, fontWeight: FontWeight.w600),
//                                   )),
//                                   Text(
//                                       Constant().amountShow(
//                                           amount: (controller.getTotalAmount() + ((controller.data.value.statut == "completed") ? (controller.data.value.advancePayment ?? 0) : 0))
//                                               .toString()),
//                                       style: TextStyle(letterSpacing: 1.0, color: ConstantColors.primary, fontWeight: FontWeight.w800)),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(
//                       height: 10,
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   "Admin commission".tr,
//                                   style: TextStyle(letterSpacing: 1.0, color: ConstantColors.subTitleTextColor, fontWeight: FontWeight.w600),
//                                 ),
//                               ),
//                               Text(
//                                 "(-${Constant().amountShow(amount: controller.adminCommission.value.toString())})",
//                                 style: const TextStyle(letterSpacing: 1.0, color: Colors.red, fontWeight: FontWeight.w600),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(
//                             height: 10,
//                           ),
//                           Text(
//                             "Note : Admin commission will be debited from your wallet balance. \nAdmin commission will apply on trip Amount minus Discount(If applicable).".tr,
//                             style: const TextStyle(color: Colors.red),
//                           )
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         });
//   }
// }
