import 'dart:async';
import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/controller/main_page_controller.dart';
import 'package:zocar_driver/helpers/devlog.dart';
import 'package:zocar_driver/helpers/loader.dart';
import 'package:zocar_driver/helpers/size_ext.dart';
import 'package:zocar_driver/page/add_bank_details/show_bank_details.dart';
import 'package:zocar_driver/page/all_rides_screen/all_rides_screen.dart';
import 'package:zocar_driver/page/auth_screens/vehicle_info_screen.dart';
import 'package:zocar_driver/page/car_service_history/car_service_history_screen.dart';
import 'package:zocar_driver/page/contact_us/contact_us_screen.dart';
import 'package:zocar_driver/page/document_status/document_status_screen.dart';
import 'package:zocar_driver/page/my_profile/my_profile_screen.dart';
import 'package:zocar_driver/page/privacy_policy/privacy_policy_screen.dart';
import 'package:zocar_driver/page/terms_of_service/terms_of_service_screen.dart';
import 'package:zocar_driver/page/wallet/wallet_screen.dart';
import 'package:zocar_driver/themes/constant_colors.dart';
import 'package:zocar_driver/themes/responsive.dart';
import 'package:zocar_driver/utils/preferences.dart';

import '../main.dart';
import '../page/how_to_use/how_to_use.dart';
import '../utils/global_functions.dart';

class MainPage extends StatefulWidget {
  MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class DrawerItem {
  final String title;
  final String icon;
  final Widget? screen;
  final String? section;
  final DrawerItemType? type;

  DrawerItem(
    this.title,
    this.icon, {
    this.screen,
    this.section,
    this.type,
  });
}

enum DrawerItemType {
  allRides,
  profile,
  wallet,
  document,
  vehicle,
  rate,
  signOut,
  ;

  bool same(DrawerItemType type) => type == this;
}

List<DrawerItem> drawerItems = [
  DrawerItem('All Rides'.tr, 'assets/icons/ic_car.svg', screen: AllRidesScreen(), type: DrawerItemType.allRides),
  DrawerItem('Documents'.tr, 'assets/icons/ic_car.svg', section: 'Vehicle & Service Management:'.tr, screen: DocumentStatusScreen(), type: DrawerItemType.document),
  DrawerItem('Vehicle Information'.tr, 'assets/icons/ic_parcel_vehicle.svg', screen: VehicleInfoScreen(), type: DrawerItemType.vehicle),
  DrawerItem('my_profile'.tr, 'assets/icons/ic_profile.svg', section: 'Account & Financials:'.tr, screen: MyProfileScreen(), type: DrawerItemType.profile),
  DrawerItem('Car Service History'.tr, 'assets/icons/ic_all_car.svg', screen: CarServiceBookHistory()),
  DrawerItem('My Earnings'.tr, 'assets/icons/ic_wallet.svg', screen: WalletScreen(), type: DrawerItemType.wallet),
  DrawerItem('Add Bank'.tr, 'assets/icons/ic_bank.svg', screen: ShowBankDetails()),
  DrawerItem('contact_us'.tr, 'assets/icons/ic_profile.svg', section: 'Settings & Support:'.tr, screen: ContactUsScreen()),
  DrawerItem('term_service'.tr, 'assets/icons/ic_terms.svg', screen: TermsOfServiceScreen()),
  DrawerItem('privacy_policy'.tr, 'assets/icons/ic_privacy.svg', screen: PrivacyPolicyScreen()),
  DrawerItem('How_to_Use'.tr, 'assets/icons/ic_lang.svg', section: 'Feedback & Support'.tr, screen: HowToUse()),
  DrawerItem('rate_business'.tr, 'assets/icons/ic_star_line.svg', type: DrawerItemType.rate),
  DrawerItem('sign_out'.tr, 'assets/icons/ic_logout.svg', type: DrawerItemType.signOut),
];

extension GetDrawerItemIndex on List<DrawerItem> {
  int getIndexOf(DrawerItemType type) => this.indexWhere((element) => element.type?.same(type) ?? false);
}

class _MainPageState extends State<MainPage> with SingleTickerProviderStateMixin {
  DateTime backPress = DateTime.now();
  late GlobalKey<ScaffoldState> _scaffoldKey;
  late AnimationController _pulseController;
  late final Widget _homeScreen;

  @override
  void initState() {
    super.initState();
    _scaffoldKey = GlobalKey<ScaffoldState>();
    _homeScreen = AllRidesScreen();
    _pulseController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetX<MainPageController>(
        init: MainPageController(),
        builder: (ctr) {
          // controller.getDrawerItem();
          final int selected = ctr.selectedDrawerIndex.value;
          final int specialColorIndex = drawerItems.getIndexOf(DrawerItemType.profile);
          final bool isHomeSreen = selected == 0; // all rides screen is home screen too
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (p, r) async {
              devlog("ctr.selectedDrawerIndex.value L: ${ctr.selectedDrawerIndex.value}");
              if (ctr.selectedDrawerIndex.value != 0) {
                ctr.selectedDrawerIndex.value = 0;
                return;
              }
              final timeGap = DateTime.now().difference(backPress);
              final cantExit = timeGap >= const Duration(seconds: 2);
              backPress = DateTime.now();
              if (cantExit) {
                const snack = SnackBar(
                  content: Text(
                    'Press Back button again to Exit',
                    style: TextStyle(color: Colors.white),
                  ),
                  duration: Duration(seconds: 2),
                  backgroundColor: Colors.black,
                );
                ScaffoldMessenger.of(context).showSnackBar(snack);

                return;
              } else {
                SystemNavigator.pop();
              }
            },
            child: Scaffold(
              key: _scaffoldKey,
              appBar: AppBar(
                backgroundColor: selected == specialColorIndex ? ConstantColors.primary : ConstantColors.background,
                elevation: isHomeSreen ? 2 : 0,
                toolbarHeight: kToolbarHeight + (isHomeSreen ? 12 : 0),
                scrolledUnderElevation: isHomeSreen ? 2 : 0,
                shadowColor: Colors.grey.shade100,
                centerTitle: true,
                actions: [
                  if (isHomeSreen) // newDesign
                    Transform.scale(
                      scale: 0.8,
                      child: CupertinoSwitch(
                        value: ctr.isActive.value,
                        inactiveTrackColor: Colors.red.withOpacity(0.3),
                        activeTrackColor: ConstantColors.primary,
                        onChanged: (v) async {
                          showLoader(context);

                          try {
                            // Validate ONLY when turning online
                            if (v) {
                              final res = await ctr.getUsrData();
                              if (!res) {
                                hideLoader();
                                return;
                              }

                              final user = ctr.userModel.value.userData!;

                              if (user.statutVehicule == "no") {
                                hideLoader();
                                _showAlertDialog(context, "vehicleInformation", ctr);
                                return;
                              }

                              if (user.isVerified == "no" || user.isVerified!.isEmpty) {
                                hideLoader();
                                _showAlertDialog(context, "document", ctr);
                                return;
                              }
                            }

                            // Common ONLINE / OFFLINE logic
                            ctr.isActive.value = v;

                            final bodyParams = {
                              'id_driver': Preferences.getInt(Preferences.userId),
                              'online': v ? 'yes' : 'no',
                            };

                            final value = await ctr.changeOnlineStatus(bodyParams);

                            if (value != null) {
                              if (value['success'] == "success") {
                                final userModel = Constant.getUserData();
                                userModel.userData!.online = value['data']['online'];
                                Preferences.setString(Preferences.user, jsonEncode(userModel.toJson()));
                              } else {
                                ShowToastDialog.showToast(value['error']);
                              }
                            }
                          } catch (e) {
                            devlogError("changeOnlineStatus error: $e");
                          } finally {
                            hideLoader();
                          }
                        },
                      ),
                    )
                ],
                title: isHomeSreen
                    ? Column(
                        children: [
                          Hero(tag: "kImgZocar", child: Image.asset(kImgZocar, width: 30.w)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 12,
                                height: 12,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (ctr.isActive.value) ...[
                                      // First pulse wave
                                      AnimatedBuilder(
                                        animation: _pulseController,
                                        builder: (context, child) {
                                          return Container(
                                            width: 6 + (14 * _pulseController.value),
                                            height: 6 + (14 * _pulseController.value),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: ConstantColors.primary.withOpacity(0.5 * (1 - _pulseController.value)),
                                            ),
                                          );
                                        },
                                      ),
                                      // Second pulse wave (delayed)
                                      AnimatedBuilder(
                                        animation: _pulseController,
                                        builder: (context, child) {
                                          final delayedValue = (_pulseController.value - 0.4).clamp(0.0, 1.0);
                                          return Container(
                                            width: 6 + (14 * delayedValue),
                                            height: 6 + (14 * delayedValue),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: ConstantColors.primary.withOpacity(0.3 * (1 - delayedValue)),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                    // Center dot
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: ctr.isActive.value ? ConstantColors.primary : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 3),
                              Text(
                                "${ctr.isActive.value ? "Online" : "Offline"}".tr,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 0.2,
                                  fontWeight: FontWeight.bold,
                                  color: ctr.isActive.value ? ConstantColors.primary : Colors.red,
                                ),
                              ),
                            ],
                          )
                        ],
                      )
                    : Text(
                        drawerItems[selected].title.toString(),
                        style: TextStyle(color: specialColorIndex == selected ? Colors.white : Colors.black),
                      ),
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GestureDetector(
                    onTap: () {
                      _scaffoldKey.currentState?.openDrawer();
                    },
                    child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: ConstantColors.primary.withOpacity(0.1),
                              blurRadius: 3,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          "assets/icons/ic_side_menu.png",
                          color: Colors.black,
                        )),
                  ),
                ),
              ),
              drawerEnableOpenDragGesture: false,
              drawer: buildAppDrawer(context, ctr),
              body: SafeArea(child: getDrawerItemWidget(selected)),
            ),
          );
        });
  }

  Widget getDrawerItemWidget(int index) {
    try {
      final item = drawerItems[index];
      final screen = item.screen ?? const SizedBox();
      return Stack(
        children: [
          Offstage(
            offstage: index != 0,
            child: _homeScreen,
          ),
          if (index != 0) screen,
        ],
      );
    } catch (e) {
      return const SizedBox();
    }
  }

  buildAppDrawer(BuildContext context, MainPageController controller) {
    return SafeArea(
      child: Drawer(
        width: Responsive.width(85, context),
        backgroundColor: AppThemeData.surface50,
        child: Column(
          children: [
            // Scrollable content with profile header and drawer items
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // Animated Profile Header
                  SliverAppBar(
                    expandedHeight: 210.0,
                    floating: false,
                    pinned: true,
                    elevation: 0,
                    backgroundColor: AppThemeData.surface50,
                    automaticallyImplyLeading: false,
                    flexibleSpace: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                        // Calculate collapse progress (0.0 = fully expanded, 1.0 = fully collapsed)
                        final double top = constraints.biggest.height;
                        final double collapseProgress = ((210.0 - top) / (210.0 - kToolbarHeight)).clamp(0.0, 1.0);

                        return FlexibleSpaceBar(
                          centerTitle: false,
                          titlePadding: EdgeInsets.only(
                            top: 5,
                            left: 16,
                            bottom: 5 + (collapseProgress * 4),
                          ),
                          title: AnimatedOpacity(
                            duration: Duration(milliseconds: 200),
                            opacity: collapseProgress,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppThemeData.primary200.withOpacity(0.3), width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(40.0),
                                    child: controller.userModel.value.userData?.photoPath?.isEmpty == true
                                        ? Image.asset("assets/images/appIcon.png", fit: BoxFit.cover)
                                        : CachedNetworkImage(
                                            imageUrl: controller.userModel.value.userData?.photoPath ?? '',
                                            fit: BoxFit.cover,
                                            errorWidget: (context, url, error) => Image.asset("assets/images/appIcon.png"),
                                          ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "${controller.userModel.value.userData!.prenom}",
                                        style: TextStyle(
                                          color: AppThemeData.grey900,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: AppThemeData.medium,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          background: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppThemeData.primary200.withOpacity(0.08),
                                  AppThemeData.surface50,
                                ],
                              ),
                            ),
                            child: AnimatedOpacity(
                              duration: Duration(milliseconds: 200),
                              opacity: 1.0 - collapseProgress,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(height: 5),
                                  Hero(
                                    tag: 'profile_image',
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppThemeData.primary200.withOpacity(0.25),
                                            blurRadius: 20,
                                            offset: Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Container(
                                        padding: EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 3,
                                          ),
                                          gradient: LinearGradient(
                                            colors: [
                                              AppThemeData.primary200.withOpacity(0.2),
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(80.0),
                                          child: controller.userModel.value.userData?.photoPath?.isEmpty == true
                                              ? Image.asset(
                                                  "assets/images/appIcon.png",
                                                  height: 80,
                                                  width: 80,
                                                  fit: BoxFit.cover,
                                                )
                                              : CachedNetworkImage(
                                                  imageUrl: controller.userModel.value.userData?.photoPath ?? '',
                                                  height: 80,
                                                  width: 80,
                                                  fit: BoxFit.cover,
                                                  progressIndicatorBuilder: (context, url, downloadProgress) => Center(
                                                    child: CupertinoActivityIndicator(),
                                                  ),
                                                  errorWidget: (context, url, error) => Image.asset(
                                                    "assets/images/appIcon.png",
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    "${controller.userModel.value.userData!.prenom} ${controller.userModel.value.userData!.nom}",
                                    style: TextStyle(
                                      color: AppThemeData.grey900,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: AppThemeData.regular,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: 2),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: AppThemeData.primary200.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppThemeData.primary200.withOpacity(0.2),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      '${controller.userModel.value.userData!.email}',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 13,
                                        fontFamily: AppThemeData.regular,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Drawer Items
                  SliverPadding(
                    padding: EdgeInsets.only(top: 8, bottom: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          var d = drawerItems[i];
                          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Visibility(
                              visible: d.section != null,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 30, bottom: 10, left: 16),
                                child: Text(
                                  d.section ?? '',
                                  style: TextStyle(
                                    color: AppThemeData.grey500Dark,
                                    fontSize: 14,
                                    fontFamily: AppThemeData.regular,
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                _scaffoldKey.currentState?.closeDrawer();
                                final item = drawerItems[i];

                                if (item.type == DrawerItemType.rate) {
                                  openAppStore();
                                } else if (item.type == DrawerItemType.signOut) {
                                  return showLogoutDialog();
                                } else {
                                  controller.selectedDrawerIndex.value = i;
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                                      SvgPicture.asset(
                                        d.icon,
                                        width: 24,
                                        height: 24,
                                        colorFilter: ColorFilter.mode(
                                          drawerItems[i].title == drawerItems[drawerItems.length - 1].title
                                              ? AppThemeData.error50
                                              : controller.selectedDrawerIndex.value == i
                                                  ? AppThemeData.primary200
                                                  : AppThemeData.grey900,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 16,
                                      ),
                                      Text(
                                        d.title,
                                        style: TextStyle(
                                          color: drawerItems[i].title == drawerItems[drawerItems.length - 1].title
                                              ? AppThemeData.error50
                                              : controller.selectedDrawerIndex.value == i
                                                  ? AppThemeData.primary200
                                                  : AppThemeData.grey900,
                                          fontSize: 16,
                                          fontFamily: AppThemeData.medium,
                                        ),
                                      ),
                                    ]),
                                  ],
                                ),
                              ),
                            ),
                            if ((drawerItems.length - 1) > i)
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 16),
                                height: 0.5,
                                color: AppThemeData.grey200,
                              ),
                          ]);
                        },
                        childCount: drawerItems.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Sticky Footer with Logo and Version
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
                border: Border(
                  top: BorderSide(
                    color: AppThemeData.grey200.withOpacity(0.5),
                    width: 1,
                  ),
                ),
              ),
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppThemeData.primary200.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppThemeData.primary200.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        kImgZocar,
                        height: 15,
                        width: 20.w,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  if (packageInfo?.version != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppThemeData.grey100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: Colors.grey.shade600,
                          ),
                          SizedBox(width: 6),
                          Text(
                            "Version ${packageInfo?.version ?? ""}",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              fontFamily: AppThemeData.regular,
                            ),
                          ),
                        ],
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

  Future<void> _showAlertDialog(BuildContext context, String type, MainPageController ctr) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Information'.tr),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('To start earning with ZoCar you need to fill in your ${type == "document" ? "documents" : "vehicle"} information'.tr),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('OK'.tr),
              onPressed: () {
                devlog("Type ==> $type");
                Get.back();
                if (type == "document") {
                  ctr.selectedDrawerIndex.value = drawerItems.getIndexOf(DrawerItemType.document);
                } else {
                  ctr.selectedDrawerIndex.value = drawerItems.getIndexOf(DrawerItemType.vehicle);
                }
              },
            ),
          ],
        );
      },
    );
  }
}
