// ignore_for_file: must_be_immutable

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/controller/phone_number_controller.dart';
import 'package:zocar_driver/helpers/app_bg.dart';
import 'package:zocar_driver/helpers/unfocusall.dart';
import 'package:zocar_driver/page/auth_screens/vehicle_info_screen.dart';
import 'package:zocar_driver/page/auth_screens/zocar_logo_widget.dart';
import 'package:zocar_driver/service/api.dart';
import 'package:zocar_driver/utils/preferences.dart';

import '../../helpers/devlog.dart';
import '../../model/user_model.dart';
import '../../themes/constant_colors.dart';
import '../main_page.dart';
import 'signup_screen.dart';

class OtpScreen extends StatelessWidget {
  String? phoneNumber;
  String? verificationId;

  OtpScreen({super.key, required this.phoneNumber, required this.verificationId});

  final controller = Get.put(PhoneNumberController());
  final textEditingController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AppBg(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        ZocarLogoWidget(),
                        // Shield Check Icon
                        // Container(
                        //   padding: const EdgeInsets.all(20),
                        //   decoration: BoxDecoration(
                        //     color: Colors.white.withOpacity(0.95),
                        //     shape: BoxShape.circle,
                        //     boxShadow: [
                        //       BoxShadow(
                        //         color: ConstantColors.primary.withOpacity(0.3),
                        //         blurRadius: 25,
                        //         offset: const Offset(0, 10),
                        //       ),
                        //     ],
                        //   ),
                        //   child: Icon(
                        //     Icons.verified_user_rounded,
                        //     size: 50,
                        //     color: ConstantColors.primary,
                        //   ),
                        // ),
                        const SizedBox(height: 32),
                        // Title
                        Text(
                          "Verify Your Number".tr,
                          style: const TextStyle(
                            fontSize: 28,
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Subtitle with phone number
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                                height: 1.5,
                              ),
                              children: [
                                TextSpan(text: "Enter the 6-digit code sent to\n".tr),
                                TextSpan(
                                  text: phoneNumber ?? "",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: ConstantColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                        // OTP Input Container
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 30,
                                offset: const Offset(0, 15),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Pinput(
                                controller: textEditingController,
                                length: 6,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                defaultPinTheme: PinTheme(
                                  height: 60,
                                  width: 50,
                                  textStyle: TextStyle(
                                    fontSize: 20,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.grey.shade100,
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                                focusedPinTheme: PinTheme(
                                  height: 60,
                                  width: 50,
                                  textStyle: TextStyle(
                                    fontSize: 20,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                    border: Border.all(
                                      color: ConstantColors.primary,
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: ConstantColors.primary.withOpacity(0.2),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                submittedPinTheme: PinTheme(
                                  height: 60,
                                  width: 50,
                                  textStyle: TextStyle(
                                    fontSize: 20,
                                    color: ConstantColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.white,
                                    border: Border.all(
                                      color: ConstantColors.primary,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                errorPinTheme: PinTheme(
                                  height: 60,
                                  width: 50,
                                  textStyle: const TextStyle(
                                    fontSize: 20,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: Colors.red.shade400,
                                    border: Border.all(
                                      color: Colors.red.shade700,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                onCompleted: (pin) {
                                  // Auto-verify when complete
                                },
                              ),
                              const SizedBox(height: 28),
                              // Verify Button
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    unfocusAll();

                                    if (textEditingController.text.length == 6) {
                                      ShowToastDialog.showLoader("Verify OTP".tr);

                                      if (1 == 1) {
                                        final verifyData = await controller.sendVerifyCode(textEditingController.text, loader: false);
                                        if (verifyData != null) {
                                          if (verifyData.error?.trim().isNotEmpty ?? false) {
                                            ShowToastDialog.closeLoader();
                                            ShowToastDialog.showToast(verifyData.error?.trim());
                                            return;
                                          }
                                          Map<String, String> bodyParams = {
                                            'phone': phoneNumber.toString(),
                                            'user_cat': "driver",
                                          };

                                          final isPhoneData = await controller.phoneNumberIsExit(bodyParams, loader: false);

                                          if (isPhoneData != null && isPhoneData.data) {
                                            if (isPhoneData.error.trim().isNotEmpty) {
                                              ShowToastDialog.closeLoader();
                                              ShowToastDialog.showToast(isPhoneData.error.trim());
                                              return;
                                            }

                                            Map<String, String> bodyParams = {
                                              'phone': phoneNumber.toString(),
                                              'user_cat': "driver",
                                            };

                                            final phoneData = await controller.getDataByPhoneNumber(bodyParams, loader: false);
                                            if (phoneData != null) {
                                              if (phoneData.error?.trim().isNotEmpty ?? false) {
                                                ShowToastDialog.closeLoader();
                                                ShowToastDialog.showToast(phoneData.error?.trim());
                                                return;
                                              }

                                              Preferences.setString(Preferences.user, jsonEncode(phoneData));
                                              UserData? userData = phoneData.userData;
                                              Preferences.setInt(Preferences.userId, int.parse(userData!.id.toString()));
                                              Preferences.setString(Preferences.accesstoken, phoneData.userData!.accesstoken.toString());
                                              API.header['accesstoken'] = Preferences.getString(Preferences.accesstoken);

                                              if (userData.statutVehicule != "yes" || userData.statutVehicule!.isEmpty) {
                                                ShowToastDialog.closeLoader();
                                                Get.to(() => VehicleInfoScreen(backToLogin: true));
                                              } else {
                                                ShowToastDialog.closeLoader();
                                                Preferences.setBoolean(Preferences.isLogin, true);
                                                Get.offAll(() => MainPage());
                                              }
                                            } else {
                                              ShowToastDialog.closeLoader();
                                              ShowToastDialog.showToast("Something went wrong.".tr);
                                            }
                                          } else {
                                            ShowToastDialog.closeLoader();
                                            Get.off(SignupScreen(
                                              phoneNumber: phoneNumber.toString(),
                                            ));
                                          }
                                        } else {
                                          ShowToastDialog.closeLoader();
                                          ShowToastDialog.showToast("Code is Invalid".tr);
                                        }
                                      } else {
                                        await controller.sendVerifyCode(textEditingController.text).then((value) async {
                                          Map<String, String> bodyParams = {
                                            'phone': phoneNumber.toString(),
                                            'user_cat': "driver",
                                          };

                                          devlog("sendVerifyCodesendVerifyCode $value");
                                          if (value == true) {
                                            await controller.phoneNumberIsExit(bodyParams).then((value) async {
                                              if (value != null) {
                                                if (value.error.trim().isNotEmpty) {
                                                  ShowToastDialog.showToast(value.error.trim());
                                                  return;
                                                }
                                                Map<String, String> bodyParams = {
                                                  'phone': phoneNumber.toString(),
                                                  'user_cat': "driver",
                                                };
                                                await controller.getDataByPhoneNumber(bodyParams).then((value2) {
                                                  if (value2 != null) {
                                                    if (value2.success == "success") {
                                                      ShowToastDialog.closeLoader();
                                                      Preferences.setString(Preferences.user, jsonEncode(value2));
                                                      UserData? userData = value2.userData;
                                                      Preferences.setInt(Preferences.userId, int.parse(userData!.id.toString()));
                                                      Preferences.setString(Preferences.accesstoken, value2.userData!.accesstoken.toString());
                                                      API.header['accesstoken'] = Preferences.getString(Preferences.accesstoken);

                                                      if (userData.statutVehicule != "yes" || userData.statutVehicule!.isEmpty) {
                                                        Get.to(() => VehicleInfoScreen(backToLogin: true));
                                                      } else {
                                                        ShowToastDialog.closeLoader();
                                                        Preferences.setBoolean(Preferences.isLogin, true);
                                                        Get.offAll(() => MainPage());
                                                      }
                                                    } else {
                                                      ShowToastDialog.closeLoader();
                                                      ShowToastDialog.showToast(value2.error);
                                                    }
                                                  } else {
                                                    ShowToastDialog.closeLoader();
                                                  }
                                                });
                                              } else {
                                                ShowToastDialog.closeLoader();
                                                Get.off(SignupScreen(
                                                  phoneNumber: phoneNumber.toString(),
                                                ));
                                              }
                                            });
                                          } else {
                                            ShowToastDialog.closeLoader();
                                            ShowToastDialog.showToast("Code is Invalid".tr);
                                          }
                                        }).catchError((error) {
                                          ShowToastDialog.closeLoader();
                                          ShowToastDialog.showToast("Code is Invalid".tr);
                                        });
                                      }
                                    } else {
                                      ShowToastDialog.showToast("Please Enter OTP".tr);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ConstantColors.primary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Text(
                                    'Verify & Continue'.tr.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        // Resend Code
                        GestureDetector(
                          onTap: () {
                            // Resend OTP logic
                            ShowToastDialog.showLoader("Resending code".tr);
                            controller.sendCode(phoneNumber ?? "").then((_) {
                              ShowToastDialog.closeLoader();
                              ShowToastDialog.showToast("Verification code sent".tr);
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.refresh_rounded,
                                  size: 18,
                                  color: ConstantColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Didn't receive code? Resend".tr,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: ConstantColors.primary,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
              // Back Button
              Positioned(
                top: 16,
                left: 16,
                child: GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: Colors.white.withOpacity(0.95),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.black87,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// // ignore_for_file: must_be_immutable
//
// import 'dart:convert';
//
// import 'package:zocar_driver/constant/show_toast_dialog.dart';
// import 'package:zocar_driver/controller/phone_number_controller.dart';
// import 'package:zocar_driver/model/user_model.dart';
// import 'package:zocar_driver/page/auth_screens/vehicle_info_screen.dart';
// import 'package:zocar_driver/page/dash_board.dart';
// import 'package:zocar_driver/service/api.dart';
// import 'package:zocar_driver/themes/button_them.dart';
// import 'package:zocar_driver/utils/Preferences.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:pinput/pinput.dart';
//
// import '../../themes/constant_colors.dart';
// import 'signup_screen.dart';
//
// class OtpScreen extends StatelessWidget {
//   String? phoneNumber;
//   String? verificationId;
//
//   OtpScreen({super.key, required this.phoneNumber, required this.verificationId});
//
//   final controller = Get.put(PhoneNumberController());
//   final textEditingController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: ConstantColors.background,
//         body: Container(
//           decoration: const BoxDecoration(
//             image: DecorationImage(
//               image: AssetImage("assets/images/login_bg.png"),
//               fit: BoxFit.cover,
//             ),
//           ),
//           child: Stack(
//             children: [
//               Center(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 22),
//                   child: SingleChildScrollView(
//                     child: Column(
//                       children: [
//                         Text(
//                           "Enter OTP".tr,
//                           style: const TextStyle(letterSpacing: 0.60, fontSize: 22, color: Colors.black, fontWeight: FontWeight.w600),
//                         ),
//                         SizedBox(
//                             width: 80,
//                             child: Divider(
//                               color: ConstantColors.yellow1,
//                               thickness: 3,
//                             )),
//                         Padding(
//                           padding: const EdgeInsets.only(top: 50),
//                           child: Pinput(
//                             controller: textEditingController,
//                             defaultPinTheme: PinTheme(
//                               height: 50,
//                               width: 50,
//                               textStyle: const TextStyle(letterSpacing: 0.60, fontSize: 16, color: Colors.black, fontWeight: FontWeight.w600),
//                               // margin: EdgeInsets.all(10),
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(10),
//                                 shape: BoxShape.rectangle,
//                                 color: Colors.white,
//                                 border: Border.all(color: ConstantColors.textFieldBoarderColor, width: 0.7),
//                               ),
//                             ),
//                             keyboardType: TextInputType.phone,
//                             textInputAction: TextInputAction.done,
//                             length: 6,
//                           ),
//                         ),
//                         Padding(
//                             padding: const EdgeInsets.only(top: 40),
//                             child: ButtonThem.buildButton(
//                               context,
//                               title: 'done'.tr,
//                               btnHeight: 50,
//                               btnColor: ConstantColors.primary,
//                               txtColor: Colors.black,
//                               onPress: () async {
//                                 FocusScope.of(context).unfocus();
//                                 if (textEditingController.text.length == 6) {
//                                   ShowToastDialog.showLoader("Verify OTP".tr);
//
//                                   if (1 == 1) {
//                                     final verifyData = await controller.sendVerifyCode(textEditingController.text, loader: false);
//                                     if (verifyData != null) {
//                                       if (verifyData.error?.trim().isNotEmpty ?? false) {
//                                         ShowToastDialog.closeLoader();
//                                         ShowToastDialog.showToast(verifyData.error?.trim());
//                                         return;
//                                       }
//                                       Map<String, String> bodyParams = {
//                                         'phone': phoneNumber.toString(),
//                                         'user_cat': "driver",
//                                       };
//
//                                       final isPhoneData = await controller.phoneNumberIsExit(bodyParams, loader: false);
//
//                                       if (isPhoneData != null && isPhoneData.data) {
//                                         if (isPhoneData.error.trim().isNotEmpty) {
//                                           ShowToastDialog.closeLoader();
//                                           ShowToastDialog.showToast(isPhoneData.error.trim());
//                                           return;
//                                         }
//
//                                         Map<String, String> bodyParams = {
//                                           'phone': phoneNumber.toString(),
//                                           'user_cat': "driver",
//                                         };
//
//                                         final phoneData = await controller.getDataByPhoneNumber(bodyParams, loader: false);
//                                         if (phoneData != null) {
//                                           if (phoneData.error?.trim().isNotEmpty ?? false) {
//                                             ShowToastDialog.closeLoader();
//                                             ShowToastDialog.showToast(phoneData.error?.trim());
//                                             return;
//                                           }
//
//                                           Preferences.setString(Preferences.user, jsonEncode(phoneData));
//                                           UserData? userData = phoneData.userData;
//                                           Preferences.setInt(Preferences.userId, int.parse(userData!.id.toString()));
//                                           Preferences.setString(Preferences.accesstoken, phoneData.userData!.accesstoken.toString());
//                                           API.header['accesstoken'] = Preferences.getString(Preferences.accesstoken);
//
//                                           if (userData.statutVehicule != "yes" || userData.statutVehicule!.isEmpty) {
//                                             ShowToastDialog.closeLoader();
//                                             Get.to(() => VehicleInfoScreen());
//                                           } else {
//                                             ShowToastDialog.closeLoader();
//                                             Preferences.setBoolean(Preferences.isLogin, true);
//                                             Get.offAll(() => DashBoard());
//                                           }
//                                         } else {
//                                           ShowToastDialog.closeLoader();
//                                           ShowToastDialog.showToast("Something went wrong.".tr);
//                                         }
//                                       } else {
//                                         ShowToastDialog.closeLoader();
//                                         Get.off(SignupScreen(
//                                           phoneNumber: phoneNumber.toString(),
//                                         ));
//                                       }
//                                     } else {
//                                       ShowToastDialog.closeLoader();
//                                       ShowToastDialog.showToast("Code is Invalid".tr);
//                                     }
//                                   } else {
//                                     await controller.sendVerifyCode(textEditingController.text).then((value) async {
//                                       Map<String, String> bodyParams = {
//                                         'phone': phoneNumber.toString(),
//                                         'user_cat': "driver",
//                                       };
//
//                                       devlog("sendVerifyCodesendVerifyCode $value");
//                                       if (value == true) {
//                                         await controller.phoneNumberIsExit(bodyParams).then((value) async {
//                                           if (value != null) {
//                                             if (value.error.trim().isNotEmpty) {
//                                               ShowToastDialog.showToast(value.error.trim());
//                                               return;
//                                             }
//                                             Map<String, String> bodyParams = {
//                                               'phone': phoneNumber.toString(),
//                                               'user_cat': "driver",
//                                             };
//                                             await controller.getDataByPhoneNumber(bodyParams).then((value2) {
//                                               if (value2 != null) {
//                                                 if (value2.success == "success") {
//                                                   ShowToastDialog.closeLoader();
//                                                   Preferences.setString(Preferences.user, jsonEncode(value2));
//                                                   UserData? userData = value2.userData;
//                                                   Preferences.setInt(Preferences.userId, int.parse(userData!.id.toString()));
//                                                   Preferences.setString(Preferences.accesstoken, value2.userData!.accesstoken.toString());
//                                                   API.header['accesstoken'] = Preferences.getString(Preferences.accesstoken);
//
//                                                   if (userData.statutVehicule != "yes" || userData.statutVehicule!.isEmpty) {
//                                                     Get.to(() => VehicleInfoScreen());
//                                                   }
//                                                   // else if (userData.photoPath == null) {
//                                                   //   Get.to(AddProfilePhotoScreen(fromOtp: true));
//                                                   // }
//                                                   // else if (userData.photoLicencePath == null) {
//                                                   //   Get.to(() => DocumentVerifyScreen(
//                                                   //         fromOtp: true,
//                                                   //       ));
//                                                   // }
//                                                   // else if (userData.photoRoadWorthyPath == null) {
//                                                   //   Get.to(() => const AddRoadWorthyDocScreen(
//                                                   //         fromOtp: true,
//                                                   //       ));
//                                                   // } else if (userData.photoCarServiceBookPath == null) {
//                                                   //   Get.to(() => AddCarServiceBookScreen(
//                                                   //         fromOtp: true,
//                                                   //       ));
//                                                   // }
//                                                   else {
//                                                     ShowToastDialog.closeLoader();
//                                                     Preferences.setBoolean(Preferences.isLogin, true);
//                                                     Get.offAll(() => DashBoard());
//
//                                                     // if(userData.statut)
//                                                     // Get.offAll(LoginScreen());
//                                                   }
//                                                 } else {
//                                                   ShowToastDialog.closeLoader();
//                                                   ShowToastDialog.showToast(value2.error);
//                                                 }
//                                               } else {
//                                                 ShowToastDialog.closeLoader();
//                                               }
//                                             });
//                                           } else {
//                                             ShowToastDialog.closeLoader();
//                                             Get.off(SignupScreen(
//                                               phoneNumber: phoneNumber.toString(),
//                                             ));
//                                           }
//                                         });
//                                       } else {
//                                         ShowToastDialog.closeLoader();
//                                         ShowToastDialog.showToast("Code is Invalid".tr);
//                                       }
//                                     }).catchError((error) {
//                                       ShowToastDialog.closeLoader();
//                                       ShowToastDialog.showToast("Code is Invalid".tr);
//                                     });
//                                   }
//                                 } else {
//                                   ShowToastDialog.showToast("Please Enter OTP".tr);
//                                 }
//                               },
//                             ))
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: GestureDetector(
//                   onTap: () {
//                     Get.back();
//                   },
//                   child: Container(
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(30),
//                         color: Colors.white,
//                         boxShadow: <BoxShadow>[
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.3),
//                             blurRadius: 10,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: const Padding(
//                         padding: EdgeInsets.all(8),
//                         child: Icon(
//                           Icons.arrow_back_ios_rounded,
//                           color: Colors.black,
//                         ),
//                       )),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
