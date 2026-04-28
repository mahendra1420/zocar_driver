import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:maps_launcher/maps_launcher.dart';
import 'package:pinput/pinput.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/controller/main_page_controller.dart';
import 'package:zocar_driver/controller/ride_details_controller.dart';
import 'package:zocar_driver/helpers/devlog.dart';
import 'package:zocar_driver/helpers/size_ext.dart';
import 'package:zocar_driver/model/ride_model.dart';
import 'package:zocar_driver/page/chats_screen/conversation_screen.dart';
import 'package:zocar_driver/themes/constant_colors.dart';
import 'package:zocar_driver/themes/custom_alert_dialog.dart';
import 'package:zocar_driver/themes/custom_dialog_box.dart';
import 'package:zocar_driver/utils/global_functions.dart';
import 'package:zocar_driver/utils/preferences.dart';
import 'package:zocar_driver/widget/star_rating.dart';

import '../../controller/all_rides_controller.dart';
import '../../helpers/location_service.dart';
import '../../helpers/polyline_main_helper.dart';
import '../../model/driver_location_update.dart';

class RouteViewScreen extends StatefulWidget {
  const RouteViewScreen({super.key});

  @override
  State<RouteViewScreen> createState() => _RouteViewScreenState();
}

class _RouteViewScreenState extends State<RouteViewScreen> {
  final controllerRideDetails = Get.put(RideDetailsController());
  final controllerDashBoard = Get.put(MainPageController());

  dynamic argumentData = Get.arguments;
  GoogleMapController? _mapcontroller;

  // Map<PolylineId, Polyline> polyLines = {};

  BitmapDescriptor? departureIcon;
  BitmapDescriptor? destinationIcon;
  BitmapDescriptor? taxiIcon;
  BitmapDescriptor? stopIcon;

  late LatLng departureLatLong;
  LatLng? destinationLatLong;

  // final Map<String, Marker> _markers = {};

  String? type;
  RideData? rideData;
  double rotation = 0.0;
  String driverEstimateArrivalTime = '';
  bool isOtpOpen = false;
  PolylineHelper polylineHelper = PolylineHelper();
  PolylinePoints polylinePoints = PolylinePoints();

  Set<Marker> get markers => _markers;
  Set<Marker> _markers = {};

  Set<Polyline> get polylines => _polylines;
  Set<Polyline> _polylines = {};

  double zoomLevel = 17;
  StreamSubscription<DocumentSnapshot>? _driverLocationSubscription;

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  List<LocationModel> get stops =>
      rideData?.stops
          ?.map(
            (e) =>
            LocationModel(
              fullAddress: "",
              mapIcon: stopIcon,
              latLng: LatLng(double.tryParse(e.latitude ?? "0") ?? 0, double.tryParse(e.longitude ?? "0") ?? 0),
            ),
      )
          .toList() ??
          [];

  @override
  void initState() {
    type = argumentData['type'];
    rideData = argumentData['data'];

    polylineHelper.clearPolylineCache();
    setIcons().then((value) {
      driverLocationUpdates();
    });
    super.initState();
  }

  @override
  void dispose() {
    _driverLocationSubscription?.cancel();
    _driverLocationSubscription = null;
    _mapcontroller?.dispose();
    super.dispose();
  }

  Future<BitmapDescriptor> loadIcon(String path, double width) async {
    try {
      devlog("load icon : ${path}");
      return await BitmapDescriptor.asset(
          const ImageConfiguration(), path, width: width);
    } catch (_) {
      devlogError("load icon error for path : ${path} and error is $_");
      return BitmapDescriptor.defaultMarker;
    }
  }

  Future<BitmapDescriptor> getMarkerIcon(String path, int width) async {
    try {
      final ByteData data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: width,
      );

      final frame = await codec.getNextFrame();
      final byteData = await frame.image.toByteData(format: ui.ImageByteFormat.png);

      return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
    } catch(e){
      return BitmapDescriptor.defaultMarker;
    }
  }

  setIcons() async {
    departureIcon = await loadIcon("assets/images/pickup.png", 30);
    destinationIcon = await loadIcon("assets/icons/dropoff.png", 30);
    taxiIcon = await loadIcon("assets/images/ic_taxi.png", 18);
    stopIcon = await loadIcon("assets/icons/location.png", 18);

    // departureIcon = await getMarkerIcon("assets/images/pickup.png", 80);
    // destinationIcon = await getMarkerIcon("assets/icons/dropoff.png", 80);
    // taxiIcon = await getMarkerIcon("assets/images/ic_taxi.png", 50);
    // stopIcon = await getMarkerIcon("assets/icons/location.png", 70);
  }

  void driverLocationUpdates() async {
    if (rideData != null) {
      if (rideData!
          .latitudeDepart
          .toString()
          .isNotEmpty) {
        departureLatLong = LatLng(double.parse(rideData!.latitudeDepart.toString()), double.parse(rideData!.longitudeDepart.toString()));
      }
      if (rideData!
          .latitudeArrivee
          .toString()
          .isNotEmpty) {
        destinationLatLong = LatLng(double.parse(rideData!.latitudeArrivee.toString()), double.parse(rideData!.longitudeArrivee.toString()));
      }

      if (rideData!.statut == "confirmed" || rideData!.statut == "on ride") {
        _startDriverLocationListener();
      } else {
        _stopDriverListener();
        await setMarkersAndPolyline(
          currentLocation: LocationModel(fullAddress: "", latLng: departureLatLong, mapIcon: departureIcon),
          stopLocations: stops,
          dropLocation: destinationLatLong == null ? null : LocationModel(fullAddress: "", latLng: destinationLatLong ?? LatLng(0, 0), mapIcon: destinationIcon),
        );
        await polylineHelper.fitMapToMarkers(_mapcontroller, markers);
      }
    }
  }

  setMarkersAndPolyline({required LocationModel? currentLocation, required List<LocationModel> stopLocations, required LocationModel? dropLocation}) async {
    await polylineHelper.setupMarkersAndPolylines(
      currentLocation: currentLocation,
      stopLocations: stopLocations,
      dropLocation: dropLocation,
      cacheId: "${rideData?.id?.toString()}_${rideData?.statut?.toString()}",
      isCalculateMarkerBearing: rideData?.isConfirmedOrOnRide == true,
      initState: () {
        _markers.clear();
      },
      updatePolylineDisplay: (points) {
        devlog(">> Polyline Points Length: ${points.length}");
        _polylines = {
          Polyline(
            polylineId: const PolylineId('Trip-Polyline'),
            endCap: Cap.roundCap,
            startCap: Cap.roundCap,
            width: 3,
            jointType: JointType.bevel,
            geodesic: true,
            color: Colors.black,
            points: points,
          )
        };
        if (mounted) {
          setState(() {});
        }
      },
      updateMarkers: (markers) {
        _markers = markers;
        if (mounted) {
          setState(() {});
        }
      },
    );
  }

  void _startDriverLocationListener() {
    if (_driverLocationSubscription != null) return; // already listening
    if (rideData == null || rideData?.idConducteur == null) return;
    _driverLocationSubscription = Constant.driverLocationUpdate.doc(rideData!.idConducteur).snapshots().listen((event) async {
      if (!event.exists) return;
      final data = event.data() as Map<String, dynamic>;
      final driverLocationModel = DriverLocationModel.fromJson(data);
      final driverLatLng = LatLng(driverLocationModel.driverLatitude, driverLocationModel.driverLongitude);
      devlog(">> Markers Length: ${markers.length}");
      String eta = 'N/A';

      Response? response;
      try {
        response = await _dio.get(
          "https://maps.googleapis.com/maps/api/distancematrix/json"
              "?units=imperial"
              "&origins=${rideData!.latitudeDepart},${rideData!.longitudeDepart}"
              "&destinations=${driverLatLng.latitude},${driverLatLng.longitude}"
              "&key=${Constant.kGoogleApiKey}",
        );

        if (response.statusCode == 200 &&
            response.data?['rows']?[0]?['elements']?[0]?['status'] == 'OK') {
          eta = response.data['rows'][0]['elements'][0]['duration']['text'];
        }
      } on DioException catch (e) {
        if (e.type == DioExceptionType.connectionError) {
          devlog("No internet / DNS issue");
        } else {
          devlog("Dio error: ${e.message}");
        }
      } catch (e) {
        devlog("Unexpected error: $e");
      }

      driverEstimateArrivalTime = eta;
      try {
        driverEstimateArrivalTime = response?.data['rows'][0]['elements'][0]['duration']['text'].toString() ?? "N/A";
      } catch (e) {
        driverEstimateArrivalTime = 'N/A';
      }
      if (mounted) {
        setState(() {});
      }
      if (rideData!.statut == 'confirmed') {
        await setMarkersAndPolyline(
          currentLocation: LocationModel(fullAddress: "", latLng: driverLatLng, mapIcon: taxiIcon),
          stopLocations: [],
          dropLocation: LocationModel(fullAddress: "", latLng: departureLatLong, mapIcon: destinationIcon),
        );
      } else if (rideData!.statut == 'on ride') {
        await setMarkersAndPolyline(
          currentLocation: LocationModel(fullAddress: "", latLng: driverLatLng, mapIcon: taxiIcon),
          stopLocations: stops,
          dropLocation: destinationLatLong == null ? null : LocationModel(fullAddress: "", latLng: destinationLatLong ?? LatLng(0, 0), mapIcon: destinationIcon),
        );
      }

      try {
        await _mapcontroller?.animateCamera(
          CameraUpdate.newLatLngZoom(driverLatLng, zoomLevel),
        );
      } catch (_) {}
    });
  }

  void _stopDriverListener() {
    _driverLocationSubscription?.cancel();
    _driverLocationSubscription = null;
  }

  void clearSavedData({bool clearMarkers = false, bool listen = true}) {
    polylineHelper.printlog("cleared");
    polylineHelper.clearPolylineCache();
    if (clearMarkers) _markers.clear();
    if (listen) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // resizeToAvoidBottomInset: false,

      body: SafeArea(
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            GoogleMap(
              padding: EdgeInsets.only(
                bottom: 32.h,
              ),
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              initialCameraPosition: CameraPosition(
                target: LatLng(
                  double.parse(rideData!.latitudeDepart!),
                  double.parse(rideData!.longitudeDepart!),
                ),
                zoom: 14.0,
              ),
              onMapCreated: (GoogleMapController controller) {
                _mapcontroller = controller;
                try {
                  _mapcontroller!.moveCamera(
                    CameraUpdate.newLatLngZoom(departureLatLong, 12),
                  );
                } catch(e){
                  devlogError("error in on map created in route view screen : $e");
                }
              },
              polylines: Set<Polyline>.from(polylines),
              markers: Set<Marker>.from(markers),
              myLocationEnabled: false,
              rotateGesturesEnabled: false,
            ),

            // Modern Status Badge
            _buildStatusChip(rideData?.statut),

            // Modern Back Button
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.black87,
                    size: 20,
                  ),
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ),

            // Modern Bottom Sheet
            SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          // Estimate Time Banner
                          if (rideData!.statut == 'confirmed')
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              margin: const EdgeInsets.only(bottom: 5),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    ConstantColors.yellow.withOpacity(0.05),
                                    ConstantColors.yellow.withOpacity(0.02),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: ConstantColors.yellow.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: ConstantColors.yellow.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.access_time,
                                      color: ConstantColors.yellow,
                                      size: 15,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Estimated Arrival'.tr,
                                            style: TextStyle(
                                              fontSize: 12,
                                              height: 2,
                                              color: Colors.grey[600],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          driverEstimateArrivalTime.isEmpty ? 'Calculating...' : driverEstimateArrivalTime,
                                          style: TextStyle(
                                            fontSize: driverEstimateArrivalTime.isEmpty ? 10 : 16,
                                            color: ConstantColors.yellow,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Driver Info Card
                          _buildDriverInfoCard(),

                          const SizedBox(height: 16),

                          // Action Buttons
                          _buildActionButtons(context),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String? status) {
    Color bgColor;
    Color textColor;
    IconData icon;

    switch (status) {
      case "new":
        bgColor = const Color(0xFFE3F2FD);
        textColor = const Color(0xFF1976D2);
        icon = Icons.fiber_new;
        break;
      case "confirmed":
        bgColor = const Color(0xFFE8F5E9);
        textColor = const Color(0xFF388E3C);
        icon = Icons.check_circle_outline;
        break;
      case "on ride":
        bgColor = const Color(0xFFFFF3E0);
        textColor = const Color(0xFFF57C00);
        icon = Icons.local_shipping_outlined;
        break;
      case "completed":
        bgColor = const Color(0xFFE8F5E9);
        textColor = const Color(0xFF2E7D32);
        icon = Icons.done_all;
        break;
      case "missed":
        bgColor = const Color(0xFFFFEBEE);
        textColor = const Color(0xFFAA0000);
        icon = Icons.call_missed_outgoing;
        break;
      default:
        bgColor = const Color(0xFFFFEBEE);
        textColor = const Color(0xFFC62828);
        icon = Icons.cancel_outlined;
    }

    return Positioned(
      top: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: textColor),
            const SizedBox(width: 6),
            Text(
              (status ?? "N/A")
                  .toUpperCase()
                  .tr,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDriverInfoCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey.withOpacity(0.05),
            Colors.grey.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Hero(
            tag: 'driver_${rideData!.id}',
            child: Container(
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
                child: rideData?.photoPath == null
                    ? Image.asset(
                  "assets/images/appIcon.png",
                  height: 70,
                  width: 70,
                  fit: BoxFit.cover,
                )
                    : CachedNetworkImage(
                  imageUrl: rideData!.photoPath.toString(),
                  height: 70,
                  width: 70,
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => Image.asset("assets/images/appIcon.png"),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rideData?.rideType == 'driver' && rideData?.existingUserId.toString() == "null" ? '${rideData?.userInfo?.name}' : '${rideData!.prenom} ${rideData!.nom}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                if (rideData?.rideType == 'driver' && rideData?.existingUserId.toString() == "null")
                  Text(
                    '${rideData?.userInfo?.email}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  )
                else
                  StarRating(
                    size: 17,
                    rating: double.parse(rideData!.moyenneDriver.toString()),
                    color: ConstantColors.yellow,
                  ),
                const SizedBox(height: 6),
                Text(
                  rideData!.dateRetour.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              if (rideData!.statut == "confirmed" && rideData!.existingUserId.toString() != "null")
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: ConstantColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () {
                      Get.to(
                        ConversationScreen(),
                        arguments: {
                          'receiverId': int.parse(rideData!.idUserApp.toString()),
                          'orderId': int.parse(rideData!.id.toString()),
                          'receiverName': '${rideData!.prenom} ${rideData!.nom}',
                          'receiverPhoto': rideData!.photoPath
                        },
                      );
                    },
                    icon: Icon(
                      Icons.chat_bubble_outline,
                      color: ConstantColors.primary,
                      size: 20,
                    ),
                    padding: const EdgeInsets.all(10),
                  ),
                ),
              if (rideData?.isShowContact ?? false)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () {
                      if (rideData!.existingUserId.toString() != "null") {
                        Constant.makePhoneCall(rideData!.phone.toString());
                      } else {
                        Constant.makePhoneCall(rideData!.userInfo!.phone.toString());
                      }
                    },
                    icon: const Icon(Icons.call, color: Colors.green, size: 20),
                    padding: const EdgeInsets.all(10),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final bool canStartRide = (rideData?.advancePayment ?? 0) == 0 ||
        rideData?.advancePaymentStatus == 1;
    return Column(
      children: [

        // NEW STATUS
        if (rideData!.statut == "new")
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
                  onPressed: () => buildShowBottomSheet(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: buildModernButton(
                  context: context,
                  label: 'Accept'.tr,
                  icon: Icons.check,
                  bgColor: ConstantColors.primary,
                  onPressed: () => _handleAccept(context),
                ),
              ),
            ],
          ),

        // CONFIRMED STATUS
        if (rideData!.statut == "confirmed")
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
                      double.parse(rideData!.latitudeDepart.toString()),
                      double.parse(rideData!.longitudeDepart.toString()),
                    );
                  },
                ),
              ),
              if(canStartRide == true)
                const SizedBox(width: 12),
              if(canStartRide == true)

                Expanded(
                child: buildModernButton(
                  context: context,
                  label: 'On Ride'.tr,
                  icon: Icons.local_shipping,
                  bgColor: ConstantColors.primary,
                  onPressed: () => _handleOnRide(context),
                ),
              ),
            ],
          ),

        // ON RIDE STATUS
        if (rideData!.statut == "on ride")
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
                      double.parse(rideData!.latitudeArrivee.toString()),
                      double.parse(rideData!.longitudeArrivee.toString()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Expanded(
              //   child: buildModernButton(
              //     context: context,
              //     label: 'Complete'.tr,
              //     icon: Icons.done_all,
              //     bgColor: Colors.green,
              //     onPressed: () => _handleComplete(context),
              //   ),
              // ),
            ],
          ),
      ],
    );
  }

  void _handleAccept(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) =>
          CustomAlertDialog(
            title: "Confirm this booking?".tr,
            onPressNegative: () => Get.back(),
            negativeButtonText: 'Cancel'.tr,
            positiveButtonText: 'Confirm'.tr,
            onPressPositive: () {
              Map<String, String> bodyParams = {
                'id_ride': rideData!.id.toString(),
                'id_user': rideData!.idUserApp.toString(),
                'driver_name': '${rideData!.prenomConducteur} ${rideData!.nomConducteur}',
                'lat_conducteur': rideData!.latitudeDepart.toString(),
                'lng_conducteur': rideData!.longitudeDepart.toString(),
                'lat_client': rideData!.latitudeArrivee.toString(),
                'lng_client': rideData!.longitudeArrivee.toString(),
                'from_id': Preferences.getInt(Preferences.userId).toString(),
              };

              controllerRideDetails.confirmedRide(bodyParams).then((value) {
                if (value != null) {
                  rideData!.statut = "confirmed";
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
                        },
                        img: Image.asset('assets/images/green_checked.png'),
                      );
                    },
                  );
                }
              });
            },
          ),
    );
  }

  void _handleOnRide(BuildContext context) async {
    if (Constant.rideOtp.toString() != 'yes' || rideData!.rideType! == 'driver') {
      showDialog(
        context: context,
        builder: (context) =>
            CustomAlertDialog(
              title: "Start this ride?".tr,
              negativeButtonText: 'No'.tr,
              positiveButtonText: 'Yes'.tr,
              onPressNegative: () => Get.back(),
              onPressPositive: () {
                Get.back();
                Map<String, String> bodyParams = {
                  'id_ride': rideData!.id.toString(),
                  'id_user': rideData!.idUserApp.toString(),
                  'use_name':
                  '${rideData!.prenomConducteur} ${rideData!.nomConducteur}',
                  'from_id': Preferences.getInt(Preferences.userId).toString(),
                  "version": "2",
                };
                controllerRideDetails.setOnRideRequest(bodyParams).then((value) {
                  if (value != null) {
                    Get.back();
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return CustomDialogBox(
                          title: "On Ride Successfully".tr,
                          descriptions: "Ride Successfully started.".tr,
                          text: "Ok".tr,
                          onPress: () {
                            Get.back();
                            Get.back();
                            AllRidesController().getAllRides();

                          },
                          img: Image.asset('assets/images/green_checked.png'),
                        );
                      },
                    );
                  }
                });
              },
            ),
      );
    } else {
      // controllerRideDetails.otpController = TextEditingController();
      isOtpOpen = true;
      setState(() {

      });
      await showDialog(
        context: context,

        builder: (context) =>
            Dialog(
              insetPadding: EdgeInsets.symmetric(horizontal: 3.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: OtpDialog(controllerRideDetails, rideData),
            ),
      );
      isOtpOpen = false;
    }
  }

  void _handleComplete(BuildContext context) {
    final TextEditingController extraDurationController = TextEditingController();
    final TextEditingController tollChargesController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 24,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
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
                        color: const Color(0xFFF0F9FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.flag_rounded,
                        color: Color(0xFF0EA5E9),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Complete Ride'.tr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'Optional: fill in any extra details'.tr,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Container(height: 1, color: const Color(0xFFF1F5F9)),
                const SizedBox(height: 24),

                // Extra Duration Field
                Text(
                  'Extra Duration (optional)'.tr,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: extraDurationController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g. 10'.tr,
                    hintStyle: const TextStyle(color: Color(0xFFCBD5E1)),
                    suffixText: 'min',
                    suffixStyle: const TextStyle(
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Icon(Icons.timer_outlined, color: Color(0xFF0EA5E9), size: 20),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 16),

                // Toll Charges Field
                Text(
                  'Toll Charges (optional)'.tr,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: tollChargesController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g. 5.00'.tr,
                    hintStyle: const TextStyle(color: Color(0xFFCBD5E1)),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Icon(Icons.toll_outlined, color: Color(0xFF10B981), size: 20),
                    ),
                    prefixText: '₹ ',
                    prefixStyle: const TextStyle(
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 28),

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
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Text(
                          'Cancel'.tr,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          // Pass null if fields are empty
                          final String? extraDuration = extraDurationController.text.trim().isEmpty
                              ? null
                              : extraDurationController.text.trim();
                          final String? tollCharges = tollChargesController.text.trim().isEmpty
                              ? null
                              : tollChargesController.text.trim();

                          Map<String, String?> bodyParams = {
                            'id_ride': rideData!.id.toString(),
                            'id_user': rideData!.idUserApp.toString(),
                            'driver_name':
                            '${rideData!.prenomConducteur} ${rideData!.nomConducteur}',
                            'from_id': Preferences.getInt(Preferences.userId).toString(),
                            'version': '2',
                            'extra_duration': extraDuration,  // null if not entered
                            'toll_charges': tollCharges,       // null if not entered
                          };

                          controllerRideDetails
                              .setCompletedRequest(bodyParams, rideData!)
                              .then((value) {
                            if (value != null) {
                              Get.back();
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return CustomDialogBox(
                                    title: 'Completed Successfully'.tr,
                                    descriptions: 'Ride Successfully completed.'.tr,
                                    text: 'Ok'.tr,
                                    onPress: () {
                                      Get.back();
                                      Get.back();
                                    },
                                    img: Image.asset('assets/images/green_checked.png'),
                                  );
                                },
                              );
                            }
                          });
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
                          'Complete Ride'.tr,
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  final resonController = TextEditingController();

  buildShowBottomSheet(BuildContext context) {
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
              padding: MediaQuery
                  .of(context)
                  .viewInsets,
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
                          child: Icon(
                            Icons.cancel_outlined,
                            color: Colors.red[700],
                            size: 24,
                          ),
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
                            color: ConstantColors.primary,
                            width: 2,
                          ),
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
                                  builder: (context) =>
                                      CustomAlertDialog(
                                        title: "Reject this booking?".tr,
                                        onPressNegative: () => Get.back(),
                                        negativeButtonText: 'No'.tr,
                                        positiveButtonText: 'Yes'.tr,
                                        onPressPositive: () {
                                          Map<String, String> bodyParams = {
                                            'id_ride': rideData!.id.toString(),
                                            'id_user': rideData!.idUserApp.toString(),
                                            'name': '${rideData!.prenomConducteur} ${rideData!.nomConducteur}',
                                            'from_id': Preferences.getInt(Preferences.userId).toString(),
                                            'user_cat': controllerRideDetails.userModel!.userData!.userCat.toString(),
                                            'reason': resonController.text.toString(),
                                            "version": "2"
                                          };
                                          controllerRideDetails.canceledRide(bodyParams).then((value) {
                                            Get.back();
                                            if (value != null) {
                                              resonController.clear();
                                              showDialog(
                                                context: context,
                                                builder: (BuildContext context) {
                                                  return CustomDialogBox(
                                                    title: "Rejected Successfully".tr,
                                                    descriptions: "Ride Successfully rejected.".tr,
                                                    text: "Ok".tr,
                                                    onPress: () {
                                                      Get.back();
                                                      Get.back();
                                                    },
                                                    img: Image.asset('assets/images/green_checked.png'),
                                                  );
                                                },
                                              );
                                            }
                                          });
                                        },
                                      ),
                                );
                              } else {
                                ShowToastDialog.showToast("Please enter a reason".tr);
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
}

class OtpDialog extends StatelessWidget {
  const OtpDialog(this.controllerRideDetails, this.rideData, {super.key});

  final RideDetailsController controllerRideDetails;
  final RideData? rideData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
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
            // autofocus: true,
            controller: controllerRideDetails.otpController,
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
                border: Border.all(
                  color: ConstantColors.primary,
                  width: 2,
                ),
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
                    if (controllerRideDetails.otpController.text.length == 6) {
                      controllerRideDetails
                          .verifyOTP(
                        userId: rideData!.idUserApp!.toString(),
                        rideId: rideData!.id!.toString(),
                      )
                          .then((value) {
                        if (value != null && value['success'] == "success") {
                          Map<String, String> bodyParams = {
                            'id_ride': rideData!.id.toString(),
                            'id_user': rideData!.idUserApp.toString(),
                            'use_name': '${rideData!.prenomConducteur} ${rideData!.nomConducteur}',
                            'from_id': Preferences.getInt(Preferences.userId).toString(),
                            "version": "2",
                          };
                          controllerRideDetails.setOnRideRequest(bodyParams).then((value) {
                            if (value != null) {
                              Get.back();
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return CustomDialogBox(
                                    title: "On Ride Successfully".tr,
                                    descriptions: "Ride Successfully started.".tr,
                                    text: "Ok".tr,
                                    onPress: () {
                                      Get.back();
                                      Get.back();
                                    },
                                    img: Image.asset('assets/images/green_checked.png'),
                                  );
                                },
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
    );
  }
}
