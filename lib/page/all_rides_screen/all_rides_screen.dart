/// driver app all rides

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide CarouselController;
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:maps_launcher/maps_launcher.dart';
import 'package:pinput/pinput.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/controller/all_rides_controller.dart';
import 'package:zocar_driver/controller/main_page_controller.dart';
import 'package:zocar_driver/helpers/devlog.dart';
import 'package:zocar_driver/helpers/is_empty_or_null_exxt.dart';
import 'package:zocar_driver/helpers/size_ext.dart';
import 'package:zocar_driver/helpers/url_launcher_helper.dart';
import 'package:zocar_driver/main.dart';
import 'package:zocar_driver/model/ride_model.dart';
import 'package:zocar_driver/page/all_rides_screen/review_added_sheet.dart';
import 'package:zocar_driver/page/all_rides_screen/ride_details_screen.dart';
import 'package:zocar_driver/page/complaint/add_complaint_screen.dart';
import 'package:zocar_driver/page/create_ride/create_ride_screen.dart';
import 'package:zocar_driver/page/review_screens/add_review_screen.dart';
import 'package:zocar_driver/page/route_view_screen/route_view_screen.dart';
import 'package:zocar_driver/themes/constant_colors.dart';
import 'package:zocar_driver/themes/custom_alert_dialog.dart';
import 'package:zocar_driver/themes/custom_dialog_box.dart';
import 'package:zocar_driver/utils/preferences.dart';
import 'package:zocar_driver/widget/star_rating.dart';

import '../../utils/global_functions.dart';

class AllRidesScreen extends StatefulWidget {
  const AllRidesScreen({super.key});

  @override
  _AllRidesScreenState createState() => _AllRidesScreenState();
}

class _AllRidesScreenState extends State<AllRidesScreen>
    with SingleTickerProviderStateMixin {
  final controllerDashBoard = Get.put(MainPageController());
  bool isShowing = true;
  int current = 0;
  final CarouselSliderController carouselController =
      CarouselSliderController();
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controllerDashBoard.imageListHeader.isNotEmpty) {
        if (isShowing) {
          isShowing = false;
          _showImageCarouselDialog(context);
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final controller = Get.find<AllRidesController>();

    if (!controller.hasMore.value || controller.isPaginating.value) return;

    final threshold = 200;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;

    if (maxScroll - current <= threshold) {
      controller.isPaginating.value = true;

      controller.getAllRides(
        isPaginate: true,
        isBgProcess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetX<AllRidesController>(
      init: AllRidesController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          // floatingActionButton: Container(
          //   decoration: BoxDecoration(
          //     borderRadius: BorderRadius.circular(16),
          //     boxShadow: [
          //       BoxShadow(
          //         color: ConstantColors.primary.withOpacity(0.3),
          //         blurRadius: 12,
          //         offset: const Offset(0, 6),
          //       ),
          //     ],
          //   ),
          //   child: FloatingActionButton(
          //     heroTag: "CreateRideScreen",
          //     backgroundColor: ConstantColors.primary,
          //     foregroundColor: Colors.white,
          //     elevation: 0,
          //     onPressed: () {
          //       if(controller.isAnyActiveRidePresent){
          //         ShowToastDialog.showToast("You have an active ride. Cannot create a new ride.".tr, position: EasyLoadingToastPosition.bottom);
          //         return;
          //       }
          //       Get.to(() => const CreateRideScreen());
          //     },
          //     child: const Icon(Icons.add_circle_outline, size: 24),
          //     // label: const Text('New Ride', style: TextStyle(fontWeight: FontWeight.w600)),
          //   ),
          // ),
          body: RefreshIndicator(
            color: ConstantColors.primary,
            backgroundColor: Colors.white,
            strokeWidth: 3,
            onRefresh: () => controller.getAllRides(isBgProcess: false),
            child: Stack(
              children: [
                Column(
                  children: [
                    Expanded(
                      child: controller.isLoading.value
                          ? Center(child: _buildModernLoader())
                          : controller.rideList.isEmpty
                              ? _buildEmptyState()
                              : Scrollbar(
                                  child: ListView.builder(
                                    controller: _scrollController,
                                    padding: EdgeInsets.only(
                                        top: 16,
                                        bottom: 100,
                                        left: 16,
                                        right: 16),
                                    itemCount: controller.rideList.length,
                                    itemBuilder: (context, index) {
                                      return _buildModernRideCard(
                                          context,
                                          controller.rideList[index],
                                          controller,
                                          index);
                                    },
                                  ),
                                ),
                    ),
                  ],
                ),
                if (controllerDashBoard.imageListFooter.isNotEmpty)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      margin: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          height: 80,
                          child: CarouselSlider.builder(
                            itemCount:
                                controllerDashBoard.imageListFooter.length,
                            options: CarouselOptions(
                              autoPlay: true,
                              viewportFraction: 0.95,
                              enlargeCenterPage: true,
                              enlargeFactor: 0.2,
                              onPageChanged: (index, reason) {
                                setState(() => current = index);
                              },
                            ),
                            itemBuilder: (context, index, realIdx) {
                              return GestureDetector(
                                onTap: () {
                                  launchURL(controllerDashBoard
                                      .imageListFooter[index].url!);
                                },
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: controllerDashBoard
                                            .imageListFooter[index]
                                            .image
                                            .isEmptyOrNull
                                        ? Icon(Icons.image)
                                        : CachedNetworkImage(
                                            imageUrl: controllerDashBoard
                                                .imageListFooter[index].image!,
                                            fit: BoxFit.cover,
                                            progressIndicatorBuilder: (context,
                                                    url, progress) =>
                                                Center(
                                                    child:
                                                        CircularProgressIndicator(
                                                            value: progress
                                                                .progress)),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.image),
                                          ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModernLoader() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ConstantColors.primary.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(ConstantColors.primary),
            strokeWidth: 3,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Loading rides...'.tr,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Icon(
                Icons.directions_car_outlined,
                size: 64,
                color: Colors.grey[300],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "No rides yet".tr,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Your ride bookings will appear here".tr,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            // ElevatedButton.icon(
            //   onPressed: () => Get.to(() => const CreateRideScreen()),
            //   icon: const Icon(Icons.add),
            //   label: const Text('Create New Ride'),
            //   style: ElevatedButton.styleFrom(
            //     backgroundColor: ConstantColors.primary,
            //     foregroundColor: Colors.white,
            //     padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            //     shape: RoundedRectangleBorder(
            //       borderRadius: BorderRadius.circular(12),
            //     ),
            //     elevation: 0,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernRideCard(BuildContext context, RideData data,
      AllRidesController controller, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: InkWell(
        onTap: () async {
          if (data.isCompleted) {
            var isDone = await Get.to(const RideDetailsScreen(),
                arguments: {"rideData": data}, transition: Transition.fadeIn);
            if (isDone != null) {
              controller.getAllRides();
            }
          } else {
            var argumentData = {'type': data.statut, 'data': data};
            if (Constant.mapType == "inappmap") {
              Get.to(const RouteViewScreen(),
                  arguments: argumentData, transition: Transition.fadeIn);
            } else {
              Constant.redirectMap(
                latitude: double.parse(data.latitudeArrivee!),
                longLatitude: double.parse(data.longitudeArrivee!),
                name: data.destinationName!,
              );
            }
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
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
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRouteInfo(data),
                    _buildJourneyInfo(data),
                    Visibility(
                      visible: !((data.advancePayment ?? 0) == 0 &&
                          data.statut == "new"),
                      child: _buildAdvancePaymentInfo(context, data),
                    ),
                    if (data.rideType.toString() == "rental_ride")
                      _buildRentalInfo(data),
                    if (data.type == "outstation_ride")
                      _buildOutstationInfo(data),
                    if (data.rideType.toString() == "normal")
                      _buildRideStats(data),
                    const SizedBox(height: 16),
                    data.advancePaymentStatus == 1 ? _buildDriverInfo(context, data) : SizedBox.shrink(),
                    const SizedBox(height: 16),
                    _buildActionButtons(context, data, controller),
                  ],
                ),
              ),
              _buildStatusChip(data.statut!, data.missedRide),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJourneyInfo(RideData data) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (data.isRejected ? Colors.grey : Colors.blue).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color:
                (data.isRejected ? Colors.grey : Colors.blue).withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.event, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Builder(builder: (context) {
                  String dateTimeString = "";
                  try {
                    final DateTime dateTime = DateFormat(
                      'dd MMM, yyyy HH:mm:ss',
                    ).parse("${data.dateRetour} ${data.heureRetour}");

                    String formatted =
                        DateFormat('dd MMM yyyy • hh:mm a').format(dateTime);
                    dateTimeString = formatted;
                  } catch (e) {
                    dateTimeString = "${data.dateRetour} ${data.heureRetour}";
                  }
                  return Text(
                    dateTimeString,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status, bool isMissed) {
    return Positioned(
      top: 0,
      right: 0,
      child: Transform.translate(
        offset: Offset(10, -10),
        child: Image.asset(
          isMissed
              ? 'assets/images/missed.png'
              : status == "new"
                  ? 'assets/images/new.png'
                  : status == "confirmed"
                      ? 'assets/images/conformed.png'
                      : status == "on ride"
                          ? 'assets/images/onride.png'
                          : status == "completed"
                              ? 'assets/images/completed.png'
                              : 'assets/images/missed.png',
          height: 120,
          width: 120,
        ),
      ),
    );
    // Color bgColor;
    // Color textColor;
    // IconData icon;
    //
    // switch (status) {
    //   case "new":
    //     bgColor = const Color(0xFFE3F2FD);
    //     textColor = const Color(0xFF1976D2);
    //     icon = Icons.fiber_new;
    //     break;
    //   case "confirmed":
    //     bgColor = const Color(0xFFE8F5E9);
    //     textColor = const Color(0xFF388E3C);
    //     icon = Icons.check_circle_outline;
    //     break;
    //   case "on ride":
    //     bgColor = const Color(0xFFFFF3E0);
    //     textColor = const Color(0xFFF57C00);
    //     icon = Icons.local_shipping_outlined;
    //     break;
    //   case "completed":
    //     bgColor = const Color(0xFFE8F5E9);
    //     textColor = const Color(0xFF2E7D32);
    //     icon = Icons.done_all;
    //     break;
    //   default:
    //     bgColor = const Color(0xFFFFEBEE);
    //     textColor = const Color(0xFFC62828);
    //     icon = Icons.cancel_outlined;
    // }
    //
    // return Container(
    //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    //   decoration: BoxDecoration(
    //     color: bgColor,
    //     borderRadius: BorderRadius.circular(20),
    //   ),
    //   child: Row(
    //     mainAxisSize: MainAxisSize.min,
    //     children: [
    //       Icon(icon, size: 16, color: textColor),
    //       const SizedBox(width: 6),
    //       Text(
    //         status.toUpperCase().tr,
    //         style: TextStyle(
    //           color: textColor,
    //           fontWeight: FontWeight.w700,
    //           fontSize: 12,
    //           letterSpacing: 0.5,
    //         ),
    //       ),
    //     ],
    //   ),
    // );
  }

  Widget _buildRouteInfo(RideData data) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 5, 40, 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 20,
            left: 12,
            bottom: 20,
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
          Column(
            children: [
              _buildLocationRow(
                icon: Icons.location_on,
                iconColor: ConstantColors.yellow,
                text: data.departName.toString(),
              ),
              if (data.stops != null && data.stops!.isNotEmpty)
                ...data.stops!.asMap().entries.map((entry) {
                  return _buildLocationRow(
                    icon: Icons.location_on_outlined,
                    iconColor: Colors.orange,
                    text: entry.value.location.toString(),
                    label: String.fromCharCode(entry.key + 65),
                  );
                }).toList(),
              if (data.type != "custom_rental_ride" &&
                  data.type != "rental_ride")
                _buildLocationRow(
                  icon: Icons.trip_origin,
                  iconColor: ConstantColors.primary,
                  text: data.destinationName?.toString() ?? '',
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow({
    required IconData icon,
    required Color iconColor,
    required String text,
    String? label,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withOpacityLike(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          // Container(
          //   padding: const EdgeInsets.all(6),
          //   decoration: BoxDecoration(
          //     color: iconColor.withOpacity(0.1),
          //     borderRadius: BorderRadius.circular(8),
          //   ),
          //   child: Icon(icon, size: 16, color: iconColor),
          // ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null)
                  Text(
                    'Stop $label',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRentalInfo(RideData data) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ConstantColors.primary.withOpacity(0.1),
                ConstantColors.primary.withOpacity(0.05)
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.schedule, size: 20, color: ConstantColors.primary),
              const SizedBox(width: 8),
              Text(
                'Rental: ${data.packageDetails?.hours} Hr, ${data.packageDetails?.kilometers} KM',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ConstantColors.primary,
                ),
              ),
            ],
          ),
        ),
        Hero(
          tag: 'stats_${data.id}',
          child: Container(
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(10),
            child: AnimatedSize(
              duration: 500.milliseconds,
              child: Row(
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
                      //       ? (num.parse(data.remainingPayment.toString()))
                      //           .toString()
                      //       : ((num.tryParse(data.remainingPayment?.toString() ?? '0') ?? 0) -
                      //       (num.tryParse(data.advancePayment?.toString() ?? '0') ?? 0))
                      //       .toString(),
                      // ),
                      value: Constant().amountShow(
                        amount: (
                            data.statut == "completed"
                                ? ((num.tryParse(data.remainingPayment.toString()) ?? 0) +
                                (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                : data.statut == "confirmed" && data.advancePaymentStatus == 0
                                ? ((num.tryParse(data.remainingPayment?.toString() ?? '0') ?? 0) -
                                (num.tryParse(data.advancePayment?.toString() ?? '0') ?? 0) +
                                (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                : data.statut == "confirmed" && data.advancePaymentStatus == 1
                                ? ((num.tryParse(data.remainingPayment.toString()) ?? 0) +
                                (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                : data.statut == "new"
                                ? ((num.tryParse(data.remainingPayment?.toString() ?? '0') ?? 0) -
                                (num.tryParse(data.advancePayment?.toString() ?? '0') ?? 0))
                                : ((num.tryParse(data.remainingPayment?.toString() ?? '0') ?? 0) +
                                (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                        ).toString(),
                      ),
                      color: ConstantColors.yellow,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildStatCard(
                icon: 'assets/icons/ic_distance.png',
                label: 'Distance'.tr,
                value: "${(double.tryParse(data.distance?.toString() ?? "0") ?? 0.0).toStringAsFixed(int.tryParse(Constant.decimal ?? "2") ?? 2)} ${data.distanceUnit ?? ""}",                                         color: ConstantColors.yellow,
              ),
            ),
            const SizedBox(width: 10),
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
    );
  }

  Widget _buildOutstationInfo(RideData data) {
    DateTime combined =
        DateTime.parse("${data.return_date} ${data.return_hour}");
    String formatted = DateFormat("dd MMM yyyy, hh:mm a").format(combined);

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.alt_route, size: 20, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Text(
                data.statutRound == "yes" ? "Round Trip".tr : "One Way".tr,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          if (data.statutRound == "yes")
            Text(
              formatted,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRideStats(RideData data) {
    return Hero(
      tag: 'stats_${data.id}',
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(16),
        ),
        padding: EdgeInsets.all(2.w),
        child: AnimatedSize(
          duration: 500.milliseconds,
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
                      value: Constant().amountShow(
                        amount: (
                            data.statut == "completed"
                                ? ((num.tryParse(data.remainingPayment.toString()) ?? 0) +
                                (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                : data.statut == "confirmed" && data.advancePaymentStatus == 0
                                ? ((num.tryParse(data.remainingPayment?.toString() ?? '0') ?? 0) -
                                (num.tryParse(data.advancePayment?.toString() ?? '0') ?? 0) +
                                (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                : data.statut == "confirmed" && data.advancePaymentStatus == 1
                                ? ((num.tryParse(data.remainingPayment.toString()) ?? 0) +
                                (num.tryParse(data.discount?.toString() ?? '0') ?? 0))
                                : data.statut == "new"
                                ? ((num.tryParse(data.remainingPayment?.toString() ?? '0') ?? 0) -
                                (num.tryParse(data.advancePayment?.toString() ?? '0') ?? 0))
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
                      value:
                          "${double.parse(data.distance.toString()).toStringAsFixed(int.parse(Constant.decimal!))} ${data.distanceUnit}",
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
    );
    // return Container(
    //   margin: const EdgeInsets.only(top: 16),
    //   child: Column(
    //     children: [
    //       Row(
    //         children: [
    //           _buildStatCard(
    //             icon: Icons.directions_car,
    //             label: 'Vehicle',
    //             value: data.vehicleTypeName.toString(),
    //           ),
    //           const SizedBox(width: 5),
    //           _buildStatCard(
    //             icon: Icons.payments,
    //             label: 'Fare',
    //             value: Constant().amountShow(
    //               amount: data.statut == "completed" ? data.totalAmount.toString() : data.montant.toString(),
    //             ),
    //           ),
    //         ],
    //       ),
    //       const SizedBox(height: 5),
    //       Row(
    //         children: [
    //           _buildStatCard(
    //             icon: Icons.social_distance,
    //             label: 'Distance',
    //             value: "${data.distance.toString()} ${data.distanceUnit.toString()}",
    //           ),
    //           const SizedBox(width: 5),
    //           _buildStatCard(
    //             icon: Icons.access_time,
    //             label: 'Duration',
    //             value: data.duree?.toString() ?? "",
    //           ),
    //         ],
    //       ),
    //     ],
    //   ),
    // );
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

  Widget _buildDriverInfo(BuildContext context, RideData data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey.withOpacity(0.05),
            Colors.grey.withOpacity(0.02)
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Hero(
            tag: 'driver_${data.id}',
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ConstantColors.primary, width: 2),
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
                    ? Image.asset("assets/images/appIcon.png",
                        height: 60, width: 60, fit: BoxFit.cover)
                    : CachedNetworkImage(
                        imageUrl: data.photoPath.toString(),
                        height: 60,
                        width: 60,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            const Center(child: CupertinoActivityIndicator()),
                        errorWidget: (context, url, error) =>
                            Image.asset("assets/images/appIcon.png"),
                      ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.rideType! == 'driver' &&
                          data.existingUserId.toString() == "null"
                      ? '${data.userInfo!.name}'
                      : '${data.prenom} ${data.nom}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                if (data.rideType! == 'driver' &&
                    data.existingUserId.toString() == "null")
                  Text(
                    '${data.userInfo!.email}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  )
                else
                  StarRating(
                    size: 16,
                    rating: double.tryParse(data.moyenneDriver.toString()) ?? 0,
                    color: ConstantColors.yellow,
                  ),
                // const SizedBox(height: 4),
                // Builder(
                //   builder: (context) {
                //     String dateTimeString = "";
                //     try {
                //       final DateTime dateTime = DateFormat(
                //         'dd MMM, yyyy HH:mm:ss',
                //       ).parse("${data.dateRetour} ${data.heureRetour}");
                //
                //       String formatted = DateFormat('dd MMM yyyy • hh:mm a').format(dateTime);
                //       dateTimeString = formatted;
                //     } catch (e) {
                //       dateTimeString = "${data.dateRetour} ${data.heureRetour}";
                //     }
                //     return Text(
                //       dateTimeString,
                //       style: TextStyle(
                //         fontSize: 12,
                //         color: Colors.grey[500],
                //       ),
                //     );
                //   }
                // ),
              ],
            ),
          ),
          if (data.isShowContact)
            Container(
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: () {
                  if (data.rideType! == 'driver' &&
                      data.existingUserId.toString() == "null") {
                    Constant.makePhoneCall(data.userInfo!.phone.toString());
                  } else {
                    Constant.makePhoneCall(data.phone.toString());
                  }
                },
                icon: const Icon(Icons.call, color: Colors.white, size: 20),
                padding: const EdgeInsets.all(12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
      BuildContext context, RideData data, AllRidesController controller) {
    final bool canStartRide = (data.advancePayment ?? 0) == 0 ||
        data.advancePaymentStatus == 1;
    return Column(
      children: [
        if (data.statut == "completed")
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: buildModernButton(
                      context: context,
                      label: data.paymentStatus == "yes"
                          ? "Paid".tr
                          : "Not Paid".tr,
                      icon: data.paymentStatus == "yes"
                          ? Icons.check_circle
                          : Icons.pending,
                      bgColor: data.paymentStatus == "yes"
                          ? Colors.green
                          : Colors.orange,
                      onPressed: () {},
                    ),
                  ),
                  if (data.existingUserId.toString() != "null") ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: buildModernButton(
                        context: context,
                        label: (!data.isReviewAdded)
                            ? 'add_review'.tr
                            : "Review Added",
                        icon: (!data.isReviewAdded) ? Icons.star_outline : null,
                        bgColor: Colors.white,
                        textColor: (!data.isReviewAdded)
                            ? ConstantColors.primary
                            : Colors.grey.shade700,
                        borderColor: (!data.isReviewAdded)
                            ? ConstantColors.primary
                            : Colors.grey.shade700,
                        onPressed: () async {
                          if (data.isReviewAdded) {
                            ReviewAddedSheet.show(
                              context,
                              givenRating:
                                  num.tryParse(data.givenRating.toString()) ??
                                      0,
                              givenComment: data.givenComment ?? "-",
                              receivedRating: num.tryParse(
                                      data.receivedRating.toString()) ??
                                  0,
                              receivedComment: data.receivedComment ?? "-",
                            );
                            return;
                          }
                          Get.to(const AddReviewScreen(),
                              arguments: {'rideData': data});
                        },
                      ),
                    ),
                  ],
                ],
              ),
              if (data.existingUserId.toString() != "null") ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: buildModernButton(
                        context: context,
                        label: 'Add Complaint'.tr,
                        icon: Icons.report_outlined,
                        bgColor: Colors.white,
                        textColor: Colors.red[700]!,
                        borderColor: Colors.red[200]!,
                        onPressed: () async {
                          Get.to(AddComplaintScreen(),
                              arguments: {"data": data, "ride_type": "ride"});
                        },
                      ),
                    ),
                    if (data.paymentStatus != "yes") const SizedBox(width: 12),
                    if (data.paymentStatus != "yes")
                      Expanded(
                        child: buildModernButton(
                          context: context,
                          label: 'Payment method'.tr,
                          icon: Icons.payment,
                          bgColor: Colors.blue.withOpacity(0.1),
                          textColor: Colors.blue.shade700,
                          borderColor: Colors.blue.shade200,
                          onPressed: () async {
                            _showPaymentMethodSheet(context, data, controller);
                          },
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        // NEW STATUS
        if (data.statut == "new")
          Row(
            children: [
              Expanded(
                child: buildModernButton(
                  context: context,
                  label: 'Reject'.tr,
                  icon: Icons.close,
                  bgColor: Colors.white,
                  textColor: Colors.red[700]!,
                  borderColor: Colors.red[200]!,
                  onPressed: () =>
                      buildShowBottomSheet(context, data, controller),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: buildModernButton(
                  context: context,
                  label: 'Accept'.tr,
                  icon: Icons.check,
                  bgColor: ConstantColors.primary,
                  onPressed: () => _handleAccept(context, data, controller),
                ),
              ),
            ],
          ),

        if (data.statut == "confirmed")
          Row(
            children: [
              Expanded(
                child: buildModernButton(
                  context: context,
                  label: 'Navigate'.tr,
                  icon: Icons.navigation,
                  bgColor: Colors.white,
                  textColor: Colors.blue[700]!,
                  borderColor: Colors.blue[200]!,
                  onPressed: () {
                    MapsLauncher.launchCoordinates(
                      double.parse(data.latitudeDepart.toString()),
                      double.parse(data.longitudeDepart.toString()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              if(canStartRide == true)
              Expanded(
                child: buildModernButton(
                  context: context,
                  label: 'On Ride'.tr,
                  icon: Icons.local_shipping,
                  bgColor: ConstantColors.primary,
                  onPressed: () => _handleOnRide(context, data, controller),
                ),
              ),
            ],
          ),

        if (data.statut == "on ride")
          Row(
            children: [
              Expanded(
                child: buildModernButton(
                  context: context,
                  label: 'Navigate'.tr,
                  icon: Icons.navigation,
                  bgColor: Colors.white,
                  textColor: Colors.blue[700]!,
                  borderColor: Colors.blue[200]!,
                  onPressed: () {
                    MapsLauncher.launchCoordinates(
                      double.parse(data.latitudeArrivee.toString()),
                      double.parse(data.longitudeArrivee.toString()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: buildModernButton(
                  context: context,
                  label: 'Pay & Complete'.tr,
                  icon: Icons.done_all,
                  bgColor: Colors.green,
                  onPressed: () => _handleComplete(context, data, controller),
                ),
              ),
            ],
          ),
        // if (data.statut == "confirmed") ...[
        //   const SizedBox(height: 12),
        //   buildModernButton(
        //     context: context,
        //     label: 'View Customer on Map'.tr,
        //     icon: Icons.location_on,
        //     bgColor: Colors.white,
        //     textColor: ConstantColors.primary,
        //     borderColor: ConstantColors.primary,
        //     onPressed: () {
        //       MapsLauncher.launchCoordinates(
        //         double.parse(data.latitudeDepart.toString()),
        //         double.parse(data.longitudeDepart.toString()),
        //       );
        //     },
        //   ),
      ],
    );
  }

  void _handleAccept(
      BuildContext context, RideData data, AllRidesController controller) {
    showDialog(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: "Confirm this booking?".tr,
        onPressNegative: () => Get.back(),
        negativeButtonText: 'Cancel'.tr,
        positiveButtonText: 'Confirm'.tr,
        onPressPositive: () {
          Map<String, String> bodyParams = {
            'id_ride': data.id.toString(),
            'id_user': data.idUserApp.toString(),
            'driver_name': '${data.prenomConducteur} ${data.nomConducteur}',
            'lat_conducteur': data.latitudeDepart.toString(),
            'lng_conducteur': data.longitudeDepart.toString(),
            'lat_client': data.latitudeArrivee.toString(),
            'lng_client': data.longitudeArrivee.toString(),
            'from_id': Preferences.getInt(Preferences.userId).toString(),
            "version": "2",
          };
          controller.confirmedRide(bodyParams).then((value) async {
            if (value != null) {
              data.statut = "confirmed";
              controller.getAllRides();
              Get.back();
              cancelRepeatingNotification();
              await showDialog(
                context: context,
                builder: (BuildContext context) => CustomDialogBox(
                  title: "Confirmed Successfully".tr,
                  descriptions: "Ride Successfully confirmed.".tr,
                  text: "Ok".tr,
                  onPress: () => Get.back(),
                  img: Image.asset('assets/images/green_checked.png'),
                ),
              );
              controller.getAllRides();
            }
          });
        },
      ),
    );
  }

  void _handleOnRide(
      BuildContext context, RideData data, AllRidesController controller) {
    if (Constant.rideOtp.toString() != 'yes' || data.rideType! == 'driver') {
      showDialog(
        context: context,
        builder: (context) => CustomAlertDialog(
          title: "Start this ride?".tr,
          negativeButtonText: 'No'.tr,
          positiveButtonText: 'Yes'.tr,
          onPressNegative: () => Get.back(),
          onPressPositive: () {
            Get.back();
            Map<String, String> bodyParams = {
              'id_ride': data.id.toString(),
              'id_user': data.idUserApp.toString(),
              'use_name': '${data.prenomConducteur} ${data.nomConducteur}',
              'from_id': Preferences.getInt(Preferences.userId).toString(),
              "version": "2",
            };
            controller.setOnRideRequest(bodyParams).then((value) {
              if (value != null) {
                controller.getAllRides();
                Get.back();
                showDialog(
                  context: context,
                  builder: (BuildContext context) => CustomDialogBox(
                    title: "On Ride Successfully".tr,
                    descriptions: "Ride Successfully started.".tr,
                    text: "Ok".tr,
                    onPress: () {},
                    img: Image.asset('assets/images/green_checked.png'),
                  ),
                );
              }
            });
          },
        ),
      );
    } else {
      controller.otpController = TextEditingController();
      showDialog(
        context: context,
        builder: (context) => Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 3.w),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: ConstantColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.pin,
                    size: 32,
                    color: ConstantColors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "Enter OTP".tr,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Ask customer for 6-digit code".tr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                Pinput(
                  autofocus: true,
                  controller: controller.otpController,
                  length: 6,
                  defaultPinTheme: PinTheme(
                    height: 56,
                    width: 52,
                    textStyle: const TextStyle(
                      fontSize: 20,
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey[100],
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                  ),
                  focusedPinTheme: PinTheme(
                    height: 56,
                    width: 52,
                    textStyle: TextStyle(
                      fontSize: 20,
                      color: ConstantColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: ConstantColors.primary.withOpacity(0.1),
                      border:
                          Border.all(color: ConstantColors.primary, width: 2),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: buildModernButton(
                        context: context,
                        label: 'Cancel'.tr,
                        icon: Icons.close,
                        bgColor: Colors.white,
                        textColor: Colors.grey[700]!,
                        borderColor: Colors.grey[300]!,
                        onPressed: () => Get.back(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: buildModernButton(
                        context: context,
                        label: 'Verify'.tr,
                        icon: Icons.check,
                        bgColor: ConstantColors.primary,
                        onPressed: () {
                          if (controller.otpController.text.length == 6) {
                            controller
                                .verifyOTP(
                              userId: data.idUserApp!.toString(),
                              rideId: data.id!.toString(),
                            )
                                .then((value) {
                              if (value != null &&
                                  value['success'] == "success") {
                                Map<String, String> bodyParams = {
                                  'id_ride': data.id.toString(),
                                  'id_user': data.idUserApp.toString(),
                                  'use_name':
                                      '${data.prenomConducteur} ${data.nomConducteur}',
                                  'from_id':
                                      Preferences.getInt(Preferences.userId)
                                          .toString(),
                                  "version": "2",
                                };
                                controller
                                    .setOnRideRequest(bodyParams)
                                    .then((value) {
                                  if (value != null) {
                                    Get.back();
                                    controller.getAllRides();
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) =>
                                          CustomDialogBox(
                                        title: "On Ride Successfully".tr,
                                        descriptions:
                                            "Ride Successfully started.".tr,
                                        text: "Ok".tr,
                                        onPress: () => Get.back(),
                                        img: Image.asset(
                                            'assets/images/green_checked.png'),
                                      ),
                                    );
                                  }
                                });
                              }
                            });
                          } else {
                            ShowToastDialog.showToast('Please Enter OTP'.tr);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  void _handleComplete(
      BuildContext context, RideData data, AllRidesController controller)
  {
    final rideId = data.id?.toString() ?? '';
    final cachedKey = rideId.isNotEmpty
        ? controller.extraAmountKeyByRideId[rideId]
        : null;

    // If extra amount already set successfully for this ride (and payment failed before),
    // go directly to payment method sheet without showing extra fields again.
    if (cachedKey != null && cachedKey.trim().isNotEmpty) {
      _showPaymentMethodSheet(
        context,
        data,
        controller,
        extraAmountKey: cachedKey,
        extraAdvanceOverride:
            controller.extraAdvanceOverrideByRideId[rideId] ?? 0.0,
      );
      return;
    }

    final TextEditingController extraKmController = TextEditingController();
    final TextEditingController extraMinController = TextEditingController();
    final TextEditingController tollChargesController = TextEditingController();
    final TextEditingController extraAdvanceAmountTakenByDriverController =
        TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 24,
                  offset: Offset(0, -4))
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: const Color(0xFFE0E0E0),
                          borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: const Color(0xFFF0F9FF),
                            borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.flag_rounded,
                            color: Color(0xFF0EA5E9), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Complete Ride'.tr,
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.3)),
                          Text('Optional: fill in any extra details'.tr,
                              style: const TextStyle(
                                  fontSize: 13, color: Color(0xFF94A3B8))),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(height: 1, color: const Color(0xFFF1F5F9)),
                  const SizedBox(height: 24),

                  // ── Usage (inside your build method) ─────────────────────────────────────────

                  _buildTextField(
                    label: 'Extra Kilometres (optional)'.tr,
                    controller: extraKmController,
                    hintText: 'e.g. 10'.tr,
                    prefixIcon: Icons.timer_outlined,
                    suffixText: 'km',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),

                  _buildTextField(
                    label: 'Extra Minutes (optional)'.tr,
                    controller: extraMinController,
                    hintText: 'e.g. 10'.tr,
                    prefixIcon: Icons.timer_outlined,
                    suffixText: 'min',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),

                  _buildTextField(
                    label: 'Toll Charges (optional)'.tr,
                    controller: tollChargesController,
                    hintText: 'e.g. 5.00'.tr,
                    prefixIcon: Icons.toll_outlined,
                    prefixText: '₹ ',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}'))
                    ],
                    accentColor: const Color(0xFF10B981),
                  ),

                  _buildTextField(
                    label: 'Extra Advance Amount Taken By Driver'.tr,
                    controller: extraAdvanceAmountTakenByDriverController,
                    hintText: 'e.g. 5.00'.tr,
                    prefixIcon: Icons.toll_outlined,
                    prefixText: '₹ ',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}'))
                    ],
                    accentColor: const Color(0xFF10B981),
                  ),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Get.back(),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side:
                                    const BorderSide(color: Color(0xFFE2E8F0))),
                          ),
                          child: Text('Cancel'.tr,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B))),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: ElevatedButton(
                          onPressed: () async {
                            final String? extraKm =
                                extraKmController.text.trim().isEmpty
                                    ? null
                                    : extraKmController.text.trim();
                            final String? extraMin =
                                extraMinController.text.trim().isEmpty
                                    ? null
                                    : extraMinController.text.trim();
                            final String? tollCharges =
                                tollChargesController.text.trim().isEmpty
                                    ? null
                                    : tollChargesController.text.trim();
                            final String? extraAdvanceAmountTakenByDriver =
                                extraAdvanceAmountTakenByDriverController.text
                                        .trim()
                                        .isEmpty
                                    ? null
                                    : extraAdvanceAmountTakenByDriverController
                                        .text
                                        .trim();

                            final extraAmountKey =
                                await controller.setExtraAmountRequest({
                              'id_ride': data.id.toString(),
                              'id_driver': data.idConducteur.toString(),
                              'id_user_app': data.idUserApp.toString(),
                              'extra_km': extraKm,
                              'extra_min': extraMin,
                              'toll_charge': tollCharges,
                              'extra_advance_amount_taken_by_driver':
                                  extraAdvanceAmountTakenByDriver,
                            });

                            if (extraAmountKey == null ||
                                extraAmountKey.trim().isEmpty) {
                              ShowToastDialog.showToast(
                                  "Unable to set extra amount. Please try again."
                                      .tr);
                              return;
                            }

                            final double extraAdvanceOverride =
                                num.tryParse(extraAdvanceAmountTakenByDriver ??
                                            "0")
                                        ?.toDouble() ??
                                    0.0;

                            Get.back();
                            _showPaymentMethodSheet(
                              context,
                              data,
                              controller,
                              extraAmountKey: extraAmountKey,
                              extraAdvanceOverride: extraAdvanceOverride,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F172A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text('Continue'.tr,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.1)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 22,
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Private Build Methods (add these inside your State class) ─────────────────

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? hintText,
    IconData? prefixIcon,
    String? prefixText,
    String? suffixText,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    Color accentColor = const Color(0xFF0EA5E9),
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569)),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF0F172A)),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFFCBD5E1)),
            suffixText: suffixText,
            suffixStyle: const TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
                fontSize: 14),
            prefixText: prefixText,
            prefixStyle: const TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
                fontSize: 15),
            prefixIcon: prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Icon(prefixIcon, color: accentColor, size: 20),
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: accentColor, width: 1.5)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _showImageCarouselDialog(BuildContext context) {
    int current = 0;
    final homeController = Get.put(MainPageController());
    final CarouselSliderController controller = CarouselSliderController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.campaign,
                                color: ConstantColors.primary, size: 24),
                            const SizedBox(width: 8),
                            const Text(
                              "Announcements",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.grey[100],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: Stack(
                        children: [
                          CarouselSlider.builder(
                            carouselController: controller,
                            itemCount: homeController.imageListHeader.length,
                            options: CarouselOptions(
                              autoPlay: true,
                              enlargeCenterPage: true,
                              viewportFraction: 1,
                              aspectRatio: 16 / 9,
                              onPageChanged: (index, reason) {
                                setState(() => current = index);
                              },
                            ),
                            itemBuilder: (context, index, realIdx) {
                              return GestureDetector(
                                onTap: () {
                                  launchURL(homeController
                                      .imageListHeader[index].url!);
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: homeController
                                                  .imageListHeader[index].image
                                                  .toString() ==
                                              "null" ||
                                          homeController
                                                  .imageListHeader[index].image
                                                  .toString() ==
                                              ""
                                      ? Icon(Icons.image)
                                      : CachedNetworkImage(
                                          imageUrl: homeController
                                              .imageListHeader[index].image!,
                                          fit: BoxFit.cover,
                                          progressIndicatorBuilder: (context,
                                                  url, progress) =>
                                              Center(
                                                  child:
                                                      CircularProgressIndicator(
                                                          value: progress
                                                              .progress)),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.image),
                                        ),
                                ),
                              );
                            },
                          ),
                          Positioned(
                            bottom: 8,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: homeController.imageListHeader
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                return GestureDetector(
                                  onTap: () =>
                                      controller.animateToPage(entry.key),
                                  child: Container(
                                    width: current == entry.key ? 24 : 8,
                                    height: 8,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      color: current == entry.key
                                          ? ConstantColors.primary
                                          : Colors.white.withOpacity(0.5),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void launchURL(String url) async {
    UrlLauncher.launchNetworkUrl(url);
  }

  final resonController = TextEditingController();

  buildShowBottomSheet(
      BuildContext context, RideData data, AllRidesController controller) {
    return showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          topLeft: Radius.circular(24),
        ),
      ),
      context: context,
      isDismissible: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: MediaQuery.of(context).viewInsets,
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.cancel_outlined,
                              color: Colors.red[700], size: 24),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "Cancel Trip".tr,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "Please provide a reason for cancellation".tr,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: resonController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: "Enter your reason here...".tr,
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                              color: ConstantColors.primary, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: buildModernButton(
                            context: context,
                            label: 'Cancel'.tr,
                            icon: Icons.close,
                            bgColor: Colors.white,
                            textColor: Colors.grey[700]!,
                            borderColor: Colors.grey[300]!,
                            onPressed: () => Get.back(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: buildModernButton(
                            context: context,
                            label: 'Confirm'.tr,
                            icon: Icons.check,
                            bgColor: Colors.red[600]!,
                            onPressed: () async {
                              if (resonController.text.isNotEmpty) {
                                Get.back();
                                showDialog(
                                  context: context,
                                  builder: (context) => CustomAlertDialog(
                                    title: "Reject this booking?".tr,
                                    onPressNegative: () => Get.back(),
                                    negativeButtonText: 'No'.tr,
                                    positiveButtonText: 'Yes'.tr,
                                    onPressPositive: () {
                                      cancelRepeatingNotification();
                                      Map<String, String> bodyParams = {
                                        'id_ride': data.id.toString(),
                                        'id_user': data.idUserApp.toString(),
                                        'name':
                                            '${data.prenomConducteur} ${data.nomConducteur}',
                                        'from_id': Preferences.getInt(
                                                Preferences.userId)
                                            .toString(),
                                        'user_cat': controller
                                            .userModel!.userData!.userCat
                                            .toString(),
                                        'reason':
                                            resonController.text.toString(),
                                        "version": "2"
                                      };
                                      controller
                                          .canceledRide(bodyParams)
                                          .then((value) {
                                        Get.back();
                                        if (value != null) {
                                          resonController.clear();
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) =>
                                                CustomDialogBox(
                                              title: "Rejected Successfully".tr,
                                              descriptions:
                                                  "Ride Successfully rejected."
                                                      .tr,
                                              text: "Ok".tr,
                                              onPress: () {
                                                Get.back();
                                                controller.getAllRides();
                                              },
                                              img: Image.asset(
                                                  'assets/images/green_checked.png'),
                                            ),
                                          );
                                        }
                                      });
                                    },
                                  ),
                                );
                              } else {
                                ShowToastDialog.showToast(
                                    "Please enter a reason".tr);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showPaymentMethodSheet(
    BuildContext context,
    RideData data,
    AllRidesController controller, {
    String? extraAmountKey,
    double? extraAdvanceOverride,
  })
  {

    if (controller.paymentSettingModel.value.cash == null &&
        controller.paymentSettingModel.value.razorpay == null) {
      controller.paymentSettingModel.value = MainPageController.getPaymentSetting();
      devlog("🔄 Force reloaded payment settings in sheet");
      devlog("cash: ${controller.paymentSettingModel.value.cash?.isEnabled}");
      devlog("razorpay: ${controller.paymentSettingModel.value.razorpay?.isEnabled}");
    }

    // Payment methods list
// ─── DEBUG LOG START ───────────────────────────────────────────
    devlog("═══════════════════════════════════════════");
    devlog("🔍 _showPaymentMethodSheet() called");
    devlog("═══════════════════════════════════════════");

    final psm = controller.paymentSettingModel.value;


    // Cash
    devlog("💵 cash object null?      ${psm.cash == null}");
    devlog("💵 cash.isEnabled:        '${psm.cash?.isEnabled}'");
    // NOTE: Your Cash Visibility logic is INVERTED — visible when isEnabled != 'true'
    // So if isEnabled is null or 'false', cash SHOWS. Double-check this!
    devlog("💵 cash WILL SHOW?        ${psm.cash?.isEnabled != 'true'}");

    // Wallet
    devlog("👛 wallet object null?    ${psm.myWallet == null}");
    devlog("👛 wallet.isEnabled:      '${psm.myWallet?.isEnabled}'");
    devlog("👛 wallet WILL SHOW?      ${psm.myWallet?.isEnabled == 'true'}");

    // Stripe
    devlog("💳 stripe object null?    ${psm.strip == null}");
    devlog("💳 stripe.isEnabled:      '${psm.strip?.isEnabled}'");
    devlog("💳 stripe WILL SHOW?      ${psm.strip?.isEnabled == 'true'}");

    // RazorPay
    devlog("🪒 razorpay object null?  ${psm.razorpay == null}");
    devlog("🪒 razorpay.isEnabled:    '${psm.razorpay?.isEnabled}'");
    devlog("🪒 razorpay WILL SHOW?    ${psm.razorpay?.isEnabled == 'true'}");

    // Wallet amount & total
    devlog("👛 walletAmount:          '${controller.walletAmount}'");
    devlog("💰 getTotalAmount():      '${controller.getTotalAmount()}'");

    // Selected radio
    devlog("🔘 selectedRadioTile:     '${controller.selectedRadioTile.value}'");
    devlog("🔘 paymentMethod:         '${controller.paymentMethod}'");
    devlog("═══════════════════════════════════════════");
    // ─── DEBUG LOG END ─────────────────────────────────────────────

    // Track selected method — pre-select based on current data if available
    String selectedId = controller.paymentMethod ?? 'cash';
    final double extraAdvance = extraAdvanceOverride ??
        (num.tryParse(data.extraAdvanceAmountTakenByDriver?.toString() ?? "0")
                ?.toDouble() ??
            0.0);

    final rideId = data.id?.toString() ?? '';
    final double remaining = (rideId.isNotEmpty
            ? controller.remainingPaymentByRideId[rideId]
            : null) ??
        (num.tryParse(data.remainingPayment?.toString() ?? "0")?.toDouble() ??
            0.0);
    final double payableAmount =
        (remaining).clamp(0, double.infinity);
    devlog("remaining--->${remaining}");
    devlog("extraAdvance--->${extraAdvance}");

    final String payableAmountText = payableAmount.toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 24,
                      offset: Offset(0, -4)),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0E0E0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.payment_outlined,
                            color: Color(0xFF2563EB), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Payment Method'.tr,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            'Select how the customer will pay'.tr,
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF94A3B8)),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  Container(height: 1, color: const Color(0xFFF1F5F9)),
                  const SizedBox(height: 20),

                  // Payment method tiles
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Text(
                              "Amount Due  ${payableAmountText}".tr,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value.cash
                                        ?.isEnabled !=
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 3.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.cash.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.cash.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "Cash",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    controller.stripe = false.obs;
                                    controller.wallet = false.obs;
                                    controller.cash = true.obs;
                                    controller.razorPay = false.obs;
                                    controller.payTm = false.obs;
                                    controller.paypal = false.obs;
                                    controller.payStack = false.obs;
                                    controller.flutterWave = false.obs;
                                    controller.mercadoPago = false.obs;
                                    controller.payFast = false.obs;
                                    controller.selectedRadioTile.value = value!;
                                    controller.paymentMethodId = controller
                                        .paymentSettingModel
                                        .value
                                        .cash!
                                        .idPaymentMethod
                                        .toString()
                                        .obs;
                                  },
                                  selected: controller.cash.value,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0, horizontal: 10),
                                            child: SizedBox(
                                              width: 80,
                                              height: 35,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6.0),
                                                child: Image.asset(
                                                  "assets/images/cash.png",
                                                ),
                                              ),
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text("Cash".tr),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value
                                        .myWallet?.isEnabled ==
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 3.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.wallet.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.wallet.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "Wallet",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    try {
                                      controller.stripe = false.obs;
                                      if (double.parse(controller.walletAmount
                                              .toString()) >=
                                          controller.getTotalAmount()) {
                                        controller.wallet = true.obs;
                                        controller.selectedRadioTile.value =
                                            value!;
                                        controller.paymentMethodId = controller
                                            .paymentSettingModel
                                            .value
                                            .myWallet!
                                            .idPaymentMethod
                                            .toString()
                                            .obs;
                                      } else {
                                        controller.wallet = false.obs;
                                      }

                                      controller.cash = false.obs;
                                      controller.razorPay = false.obs;
                                      controller.payTm = false.obs;
                                      controller.paypal = false.obs;
                                      controller.payStack = false.obs;
                                      controller.flutterWave = false.obs;
                                      controller.mercadoPago = false.obs;
                                      controller.payFast = false.obs;
                                    } catch (e) {}
                                  },
                                  selected: controller.wallet.value,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0, horizontal: 10),
                                            child: SizedBox(
                                              width: 80,
                                              height: 35,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6.0),
                                                child: Image.asset(
                                                  "assets/icons/walltet_icons.png",
                                                ),
                                              ),
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text("Wallet".tr),
                                                const Spacer(),
                                                // Text(
                                                //   Constant().amountShow(amount: controller.walletAmount.value.toString()),
                                                // ),
                                              ],
                                            ),
                                            // double.parse(strToDouble(controller.walletAmount.value.toString())) >= controller.getTotalAmount()
                                            //     ? Text(
                                            //   "Sufficient Balance".tr,
                                            //   style: const TextStyle(
                                            //     color: Colors.green,
                                            //     fontSize: 12,
                                            //   ),
                                            // )
                                            //     : Text(
                                            //   "Your Wallet doesn't have sufficient balance".tr,
                                            //   textAlign: TextAlign.end,
                                            //   style: const TextStyle(color: Colors.red, fontSize: 12),
                                            // ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value.strip
                                        ?.isEnabled ==
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 3.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.stripe.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.stripe.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "Stripe",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    controller.stripe = true.obs;
                                    controller.wallet = false.obs;
                                    controller.cash = false.obs;
                                    controller.razorPay = false.obs;
                                    controller.payTm = false.obs;
                                    controller.paypal = false.obs;
                                    controller.payStack = false.obs;
                                    controller.flutterWave = false.obs;
                                    controller.mercadoPago = false.obs;
                                    controller.payFast = false.obs;
                                    controller.selectedRadioTile.value = value!;
                                    controller.paymentMethodId = controller
                                        .paymentSettingModel
                                        .value
                                        .strip!
                                        .idPaymentMethod
                                        .toString()
                                        .obs;
                                  },
                                  selected: controller.stripe.value,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0, horizontal: 10),
                                            child: SizedBox(
                                              width: 80,
                                              height: 35,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6.0),
                                                child: Image.asset(
                                                  "assets/images/stripe.png",
                                                ),
                                              ),
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text("Stripe".tr),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value
                                        .payStack?.isEnabled ==
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 3.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.payStack.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.payStack.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "PayStack",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    controller.stripe = false.obs;
                                    controller.wallet = false.obs;
                                    controller.cash = false.obs;
                                    controller.razorPay = false.obs;
                                    controller.payTm = false.obs;
                                    controller.paypal = false.obs;
                                    controller.payStack = true.obs;
                                    controller.flutterWave = false.obs;
                                    controller.mercadoPago = false.obs;
                                    controller.payFast = false.obs;
                                    controller.selectedRadioTile.value = value!;
                                    controller.paymentMethodId = controller
                                        .paymentSettingModel
                                        .value
                                        .payStack!
                                        .idPaymentMethod
                                        .toString()
                                        .obs;
                                  },
                                  selected: controller.payStack.value,
                                  //selectedRadioTile == "strip" ? true : false,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0, horizontal: 10),
                                            child: SizedBox(
                                              width: 80,
                                              height: 35,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6.0),
                                                child: Image.asset(
                                                  "assets/images/paystack.png",
                                                ),
                                              ),
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text("PayStack".tr),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value
                                        .flutterWave?.isEnabled ==
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 3.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.flutterWave.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.flutterWave.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "FlutterWave",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    controller.stripe = false.obs;
                                    controller.wallet = false.obs;
                                    controller.cash = false.obs;
                                    controller.razorPay = false.obs;
                                    controller.payTm = false.obs;
                                    controller.paypal = false.obs;
                                    controller.payStack = false.obs;
                                    controller.flutterWave = true.obs;
                                    controller.mercadoPago = false.obs;
                                    controller.payFast = false.obs;
                                    controller.selectedRadioTile.value = value!;
                                    controller.paymentMethodId.value =
                                        controller.paymentSettingModel.value
                                            .flutterWave!.idPaymentMethod
                                            .toString();
                                  },
                                  selected: controller.flutterWave.value,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0, horizontal: 10),
                                            child: SizedBox(
                                              width: 80,
                                              height: 35,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6.0),
                                                child: Image.asset(
                                                  "assets/images/flutterwave.png",
                                                ),
                                              ),
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text("FlutterWave".tr),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value
                                        .razorpay?.isEnabled ==
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 3.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.razorPay.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.razorPay.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "RazorPay",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    controller.stripe = false.obs;
                                    controller.wallet = false.obs;
                                    controller.cash = false.obs;
                                    controller.razorPay = true.obs;
                                    controller.payTm = false.obs;
                                    controller.paypal = false.obs;
                                    controller.payStack = false.obs;
                                    controller.flutterWave = false.obs;
                                    controller.mercadoPago = false.obs;
                                    controller.payFast = false.obs;
                                    controller.selectedRadioTile.value = value!;
                                    controller.paymentMethodId.value =
                                        controller.paymentSettingModel.value
                                            .razorpay!.idPaymentMethod
                                            .toString();
                                  },
                                  selected: controller.razorPay.value,
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 3.0, horizontal: 10),
                                            child: SizedBox(
                                                width: 80,
                                                height: 35,
                                                child: Image.asset(
                                                    "assets/images/razorpay_@3x.png")),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text("RazorPay".tr),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value
                                        .payFast?.isEnabled ==
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 4.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.payFast.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.payFast.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "PayFast",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    controller.stripe = false.obs;
                                    controller.wallet = false.obs;
                                    controller.cash = false.obs;
                                    controller.razorPay = false.obs;
                                    controller.payTm = false.obs;
                                    controller.paypal = false.obs;
                                    controller.payStack = false.obs;
                                    controller.flutterWave = false.obs;
                                    controller.mercadoPago = false.obs;
                                    controller.payFast = true.obs;
                                    controller.selectedRadioTile.value = value!;
                                    controller.paymentMethodId.value =
                                        controller.paymentSettingModel.value
                                            .payFast!.idPaymentMethod
                                            .toString();
                                  },
                                  selected: controller.payFast.value,
                                  //selectedRadioTile == "strip" ? true : false,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0, horizontal: 10),
                                            child: SizedBox(
                                              width: 80,
                                              height: 35,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6.0),
                                                child: Image.asset(
                                                  "assets/images/payfast.png",
                                                ),
                                              ),
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text("Pay Fast".tr),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value.paytm
                                        ?.isEnabled ==
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 3.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.payTm.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.payTm.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "PayTm",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    controller.stripe = false.obs;
                                    controller.wallet = false.obs;
                                    controller.cash = false.obs;
                                    controller.razorPay = false.obs;
                                    controller.payTm = true.obs;
                                    controller.paypal = false.obs;
                                    controller.payStack = false.obs;
                                    controller.flutterWave = false.obs;
                                    controller.mercadoPago = false.obs;
                                    controller.payFast = false.obs;
                                    controller.selectedRadioTile.value = value!;
                                    controller.paymentMethodId.value =
                                        controller.paymentSettingModel.value
                                            .paytm!.idPaymentMethod
                                            .toString();
                                  },
                                  selected: controller.payTm.value,
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 3.0, horizontal: 10),
                                            child: SizedBox(
                                                width: 80,
                                                height: 35,
                                                child: Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 3.0),
                                                  child: Image.asset(
                                                    "assets/images/paytm_@3x.png",
                                                  ),
                                                )),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text("Paytm".tr),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value
                                        .mercadopago?.isEnabled ==
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 4.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.mercadoPago.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.mercadoPago.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "MercadoPago",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    controller.stripe = false.obs;
                                    controller.wallet = false.obs;
                                    controller.cash = false.obs;
                                    controller.razorPay = false.obs;
                                    controller.payTm = false.obs;
                                    controller.paypal = false.obs;
                                    controller.payStack = false.obs;
                                    controller.flutterWave = false.obs;
                                    controller.mercadoPago = true.obs;
                                    controller.payFast = false.obs;
                                    controller.selectedRadioTile.value = value!;
                                    controller.paymentMethodId.value =
                                        controller.paymentSettingModel.value
                                            .mercadopago!.idPaymentMethod
                                            .toString();
                                  },
                                  selected: controller.mercadoPago.value,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0, horizontal: 10),
                                            child: SizedBox(
                                              width: 80,
                                              height: 35,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6.0),
                                                child: Image.asset(
                                                  "assets/images/mercadopago.png",
                                                ),
                                              ),
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text("Mercado Pago".tr),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                          Visibility(
                            visible: controller.paymentSettingModel.value.payPal
                                        ?.isEnabled ==
                                    "true"
                                ? true
                                : false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 3.0, horizontal: 2),
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                elevation: controller.paypal.value ? 0 : 2,
                                child: RadioListTile(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      side: BorderSide(
                                          color: controller.paypal.value
                                              ? ConstantColors.primary
                                              : Colors.transparent)),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  controlAffinity:
                                      ListTileControlAffinity.trailing,
                                  value: "PayPal",
                                  groupValue:
                                      controller.selectedRadioTile.value,
                                  onChanged: (String? value) {
                                    controller.stripe = false.obs;
                                    controller.wallet = false.obs;
                                    controller.cash = false.obs;
                                    controller.razorPay = false.obs;
                                    controller.payTm = false.obs;
                                    controller.paypal = true.obs;
                                    controller.payStack = false.obs;
                                    controller.flutterWave = false.obs;
                                    controller.mercadoPago = false.obs;
                                    controller.payFast = false.obs;
                                    controller.selectedRadioTile.value = value!;
                                    controller.paymentMethodId.value =
                                        controller.paymentSettingModel.value
                                            .payPal!.idPaymentMethod
                                            .toString();
                                  },
                                  selected: controller.paypal.value,
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 3.0, horizontal: 10),
                                            child: SizedBox(
                                                width: 80,
                                                height: 35,
                                                child: Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 3.0),
                                                  child: Image.asset(
                                                      "assets/images/paypal_@3x.png"),
                                                )),
                                          )),
                                      const SizedBox(
                                        width: 20,
                                      ),
                                      Text("PayPal".tr),
                                    ],
                                  ),
                                  //toggleable: true,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Confirm button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        // Save / apply selected payment method
                        // You can call your controller method here, e.g.:
                        // controller.updatePaymentMethod(data.id, selectedId);
                        controller.paymentMethod = selectedId;

                        final double extraAdvance = num.tryParse(data
                                        .extraAdvanceAmountTakenByDriver
                                        ?.toString() ??
                                    "0")
                                ?.toDouble() ??
                            0.0;

                        final rideId = data.id?.toString() ?? '';
                        final double remaining = (rideId.isNotEmpty
                                ? controller.remainingPaymentByRideId[rideId]
                                : null) ??
                            (num.tryParse(data.remainingPayment?.toString() ??
                                        "0")
                                    ?.toDouble() ??
                                0.0);

                        final double payableAmount = (remaining)
                            .clamp(0, double.infinity);

                        final String payableAmountText =
                            payableAmount.toString();

                        if (controller.selectedRadioTile.value == "RazorPay") {
                          Get.back();
                          final imageUrl =
                              await controller.createRazorpayQrImageUrl(
                            amount: payableAmount,
                            rideId: data.id ?? '',
                          );
                          if (imageUrl != null && mounted) {
                            Get.to(() => RazorpayQrFullScreen(
                                  imageUrl: imageUrl,
                                  rideData: data,
                                  extraAmountKey: extraAmountKey,
                                ));
                          }
                        } else if (controller.selectedRadioTile.value ==
                            "Wallet") {
                          List taxList = [];

                          Constant.taxList.forEach((v) {
                            taxList.add(v.toJson());
                          });
                          devlog(
                              "payableAmountText------>${payableAmountText}");
                          Map<String, dynamic> bodyParams = {
                            'id_ride': data.id ?? '',
                            'id_driver': data.idConducteur.toString(),
                            'id_user_app': data.idUserApp.toString(),
                            'amount': payableAmountText,
                            'paymethod': controller.selectedRadioTile.value,
                            'discount':
                                controller.discountAmount.value.toString(),
                            'tip': controller.tipAmount.value.toString(),
                            'tax': taxList,
                            'transaction_id': DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            'commission': Preferences.getString(
                                Preferences.admincommission),
                            'payment_status': "success",
                          };
                          devlog("amount in wallet  ---->$payableAmountText");

                          final paymentRes =
                              await controller.walletDebitAmountRequest(
                                  bodyParams);
                          if (paymentRes != null) {
                            controller.getAllRides();
                            ShowToastDialog.showToast(
                                "Payment successfully completed".tr);
                            if (extraAmountKey != null &&
                                extraAmountKey.trim().isNotEmpty) {
                              final completeRes =
                                  await controller.setCompletedRequest({
                                'id_ride': data.id.toString(),
                                'id_user': data.idUserApp.toString(),
                                'driver_name':
                                    '${data.prenomConducteur} ${data.nomConducteur}',
                                'from_id': Preferences.getInt(Preferences.userId)
                                    .toString(),
                                'version': '2',
                                'key': extraAmountKey,
                              }, data);
                              if (completeRes != null) {
                                controller.getAllRides();
                                controller.clearExtraAmountCacheForRide(
                                    data.id.toString());
                                ShowToastDialog.showToast(
                                    "Ride successfully completed".tr);
                              }
                            }
                            Get.back(result: true); // close payment sheet
                          } else {
                            ShowToastDialog.closeLoader();
                          }

                          // if (walletBalance >= payableAmount) {
                          //
                          // }
                          // else {
                          //   ShowToastDialog.showToast("Insufficient wallet balance".tr);
                          // }
                        } else if (controller.selectedRadioTile.value ==
                            "Cash") {
                          List taxList = [];

                          Constant.taxList.forEach((v) {
                            taxList.add(v.toJson());
                          });
                          Map<String, dynamic> bodyParams = {
                            'id_ride': data.id ?? '',
                            'id_driver': data.idConducteur.toString(),
                            'id_user_app': data.idUserApp.toString(),
                            'amount': payableAmountText,
                            'paymethod': controller.selectedRadioTile.value,
                            'discount':
                                controller.discountAmount.value.toString(),
                            'tip': controller.tipAmount.value.toString(),
                            'tax': taxList,
                            'transaction_id': DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            'commission': Preferences.getString(
                                Preferences.admincommission),
                            'payment_status': "success",
                            "coupon_id": controller.selectedPromoId.value,
                            "assign_id": controller.selectedAssignId.value,
                          };
                          devlog("amount in cash ---->$payableAmountText");
                          final paymentRes =
                              await controller.cashPaymentRequest1(bodyParams);
                          if (paymentRes != null) {
                            controller.getAllRides();
                            ShowToastDialog.showToast(
                                "Payment successfully completed".tr);
                            if (extraAmountKey != null &&
                                extraAmountKey.trim().isNotEmpty) {
                              final completeRes =
                                  await controller.setCompletedRequest({
                                'id_ride': data.id.toString(),
                                'id_user': data.idUserApp.toString(),
                                'driver_name':
                                    '${data.prenomConducteur} ${data.nomConducteur}',
                                'from_id': Preferences.getInt(Preferences.userId)
                                    .toString(),
                                'version': '2',
                                'key': extraAmountKey,
                              }, data);
                              if (completeRes != null) {
                                controller.getAllRides();
                                controller.clearExtraAmountCacheForRide(
                                    data.id.toString());
                                ShowToastDialog.showToast(
                                    "Ride successfully completed".tr);
                              }
                            }
                            Get.back(result: true); // close payment sheet
                          } else {
                            ShowToastDialog.closeLoader();
                          }
                        } else {
                          Get.back();
                          // ShowToastDialog.showToast(
                          //   'Payment method set to ${paymentMethods.firstWhere((m) => m['id'] == selectedId)['label']}'.tr,
                          //   position: EasyLoadingToastPosition.bottom,
                          // );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Confirm Payment Method'.tr,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String strToDouble(String value) {
    bool isDouble = double.tryParse(value) == null;
    if (!isDouble) {
      String val = double.parse(value)
          .toStringAsFixed(int.parse(Constant.decimal ?? "2"));
      return val;
    }
    return '0.0';
  }

  showLoadingAlert(BuildContext context) {
    return showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const CircularProgressIndicator(),
              Text('Please wait!!'.tr),
            ],
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const SizedBox(
                  height: 15,
                ),
                Text(
                  'Please wait!! while completing Transaction'.tr,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(
                  height: 15,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  final Razorpay razorPayController = Razorpay();

  Widget _buildAdvancePaymentInfo(BuildContext context, RideData data) {
    if (data.advancePayment == null || data.advancePayment == 0) {
      return const SizedBox();
    }
    final bool isPaid = data.advancePaymentStatus == 1;

    return data.statut == "completed"
    || data.statut == 'missed' ? SizedBox() : Container(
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
                  "${isPaid ? "Customer Approved! You can start the ride." : "Waiting for customer Approval"}",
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

class RazorpayQrFullScreen extends StatefulWidget {
  const RazorpayQrFullScreen({
    super.key,
    required this.imageUrl,
    required this.rideData,
    this.extraAmountKey,
  });

  final String imageUrl;
  final RideData rideData;
  final String? extraAmountKey;

  @override
  State<RazorpayQrFullScreen> createState() => _RazorpayQrFullScreenState();
}

class _RazorpayQrFullScreenState extends State<RazorpayQrFullScreen> {
  late final AllRidesController _allRidesController;

  @override
  void initState() {
    super.initState();
    _allRidesController = Get.find<AllRidesController>();
    _allRidesController.isRazorpayQrScreenOpen.value = true;
  }

  @override
  void dispose() {
    _allRidesController.isRazorpayQrScreenOpen.value = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pay via QR Code"),
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // const Text(
                //   "Scan QR to pay",
                //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                // ),
                // const SizedBox(height: 20),
                Expanded(
                  child: InteractiveViewer(
                    child: Image.network(
                      height: double.infinity,
                      width: double.infinity,
                      widget.imageUrl,
                      fit: BoxFit.fill,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Text("Unable to load QR image"),
                        );
                      },
                    ),
                  ),
                ),
                if (widget.extraAmountKey != null &&
                    widget.extraAmountKey!.trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final completeRes =
                            await _allRidesController.setCompletedRequest({
                          'id_ride': widget.rideData.id.toString(),
                          'id_user': widget.rideData.idUserApp.toString(),
                          'driver_name':
                              '${widget.rideData.prenomConducteur} ${widget.rideData.nomConducteur}',
                          'from_id':
                              Preferences.getInt(Preferences.userId).toString(),
                          'version': '2',
                          'key': widget.extraAmountKey,
                        }, widget.rideData);
                        if (completeRes != null) {
                          _allRidesController.getAllRides();
                          ShowToastDialog.showToast(
                              "Ride successfully completed".tr);
                          if (mounted) {
                            Get.back();
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        "Payment Received, Complete Ride".tr,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
