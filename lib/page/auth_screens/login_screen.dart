import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/controller/login_conroller.dart';
import 'package:zocar_driver/helpers/app_bg.dart';
import 'package:zocar_driver/page/auth_screens/forgot_password.dart';
import 'package:zocar_driver/page/auth_screens/mobile_number_screen.dart';
import 'package:zocar_driver/page/auth_screens/vehicle_info_screen.dart';
import 'package:zocar_driver/page/auth_screens/zocar_logo_widget.dart';
import 'package:zocar_driver/themes/constant_colors.dart';
import 'package:zocar_driver/themes/text_field_them.dart';
import 'package:zocar_driver/utils/preferences.dart';

import '../../helpers/unfocusall.dart';
import '../../model/user_model.dart';
import '../main_page.dart';

class LoginScreen extends StatefulWidget {
  LoginScreen({super.key});


  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final controller = Get.put(LoginController());
  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
   final _phoneController = TextEditingController();
   final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBg(
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ZocarLogoWidget(),
                    // Logo or Icon (optional)
                    // Container(
                    //   padding: const EdgeInsets.all(20),
                    //   decoration: BoxDecoration(
                    //     color: Colors.white.withOpacity(0.9),
                    //     shape: BoxShape.circle,
                    //     boxShadow: [
                    //       BoxShadow(
                    //         color: ConstantColors.primary.withOpacity(0.2),
                    //         blurRadius: 20,
                    //         offset: const Offset(0, 10),
                    //       ),
                    //     ],
                    //   ),
                    //   child: Icon(
                    //     Icons.local_taxi,
                    //     size: 50,
                    //     color: ConstantColors.primary,
                    //   ),
                    // ),
                    const SizedBox(height: 32),
                    // Title
                    Text(
                      "Welcome Back".tr,
                      style: const TextStyle(
                        fontSize: 28,
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Login with Email".tr,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Form Container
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
                      child: Form(
                        key: _loginFormKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Email Field
                            TextFieldThem.boxBuildTextField(
                              hintText: 'email'.tr,
                              controller: _phoneController,
                              textInputType: TextInputType.emailAddress,
                              contentPadding: EdgeInsets.zero,
                              capitalization: TextCapitalization.none,
                              validators: (String? value) {
                                if (value!.isNotEmpty) {
                                  return null;
                                } else {
                                  return 'required'.tr;
                                }
                              },
                            ),
                            const SizedBox(height: 20),
                            // Password Field

                            TextFieldThem.boxBuildTextField(
                              hintText: 'password'.tr,
                              controller: _passwordController,
                              textInputType: TextInputType.text,
                              obscureText: !_isPasswordVisible,
                              contentPadding: EdgeInsets.zero,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                  size: 16,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                              ),
                              validators: (String? value) {
                                if (value != null && value.isNotEmpty) {
                                  return null;
                                } else {
                                  return 'required'.tr;
                                }
                              },
                            ),

                            const SizedBox(height: 16),
                            // Forgot Password
                            Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: () {
                                  unfocusAll();
                                  Get.to(
                                    () => ForgotPasswordScreen(),
                                    duration: const Duration(milliseconds: 300),
                                    transition: Transition.rightToLeft,
                                  );
                                },
                                child: Text(
                                  "forgot".tr,
                                  style: TextStyle(
                                    color: ConstantColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            // Login Button
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (_loginFormKey.currentState!.validate()) {
                                    Map<String, String> bodyParams = {
                                      'email': _phoneController.text.trim(),
                                      'mdp': _passwordController.text,
                                      'user_cat': 'driver',
                                    };
                                    unfocusAll();
                                    await controller.loginAPI(bodyParams).then((value) {
                                      if (value != null) {
                                        if (value.success == "success") {
                                          Preferences.setString(Preferences.user, jsonEncode(value));
                                          UserData? userData = value.userData;
                                          Preferences.setInt(Preferences.userId, int.parse(userData!.id.toString()));
                                          if (userData.statutVehicule != "yes" || userData.statutVehicule!.isEmpty) {
                                            Get.to(() => VehicleInfoScreen(backToLogin: true), duration: const Duration(milliseconds: 400), transition: Transition.rightToLeft);
                                          } else {
                                            Preferences.setBoolean(Preferences.isLogin, true);
                                            Get.offAll(() => MainPage(), duration: const Duration(milliseconds: 400), transition: Transition.rightToLeft);
                                          }
                                        } else {
                                          ShowToastDialog.showToast(value.error);
                                        }
                                      }
                                    });
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ConstantColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                  shadowColor: ConstantColors.primary.withOpacity(0.3),
                                ),
                                child: Text(
                                  'log in'.tr.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Divider with OR
                            Row(
                              children: [
                                Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    'OR',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Phone Login Button
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  unfocusAll();
                                  Get.to(
                                    MobileNumberScreen(isLogin: true),
                                    duration: const Duration(milliseconds: 300),
                                    transition: Transition.fade,
                                  );
                                },
                                icon: Icon(
                                  Icons.phone_android_rounded,
                                  color: ConstantColors.primary,
                                  size: 20,
                                ),
                                label: Text(
                                  'Login With Phone Number'.tr,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                    color: ConstantColors.primary,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: ConstantColors.primary, width: 2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  backgroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                children: [
                  TextSpan(
                    text: "You don't have an account yet?".tr,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  TextSpan(text: "  "),
                  TextSpan(
                    text: 'SIGNUP'.tr,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: ConstantColors.primary,
                      fontSize: 15,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        unfocusAll();
                        Get.to(
                          () => MobileNumberScreen(isLogin: false),
                          duration: const Duration(milliseconds: 300),
                          transition: Transition.fade,
                        );
                      },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// @Deprecated("made new design for this.")
// class LoginScreen2 extends StatelessWidget {
//   LoginScreen2({super.key});
//
//   final controller = Get.put(LoginController());
//   static final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   static final _emailController = TextEditingController();
//   static final _passwordController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: ConstantColors.background,
//       body: Container(
//         decoration: const BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage("assets/images/login_bg.png"),
//             fit: BoxFit.cover,
//           ),
//         ),
//         child: Center(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 22),
//             child: SingleChildScrollView(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   Text(
//                     "Login with Email".tr,
//                     style: const TextStyle(letterSpacing: 0.60, fontSize: 22, color: Colors.black, fontWeight: FontWeight.w600),
//                   ),
//                   SizedBox(
//                       width: 80,
//                       child: Divider(
//                         color: ConstantColors.primary,
//                         thickness: 3,
//                       )),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 30),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           TextFieldThem.boxBuildTextField(
//                             hintText: 'email'.tr,
//                             controller: _emailController,
//                             textInputType: TextInputType.emailAddress,
//                             contentPadding: EdgeInsets.zero,
//                             validators: (String? value) {
//                               if (value!.isNotEmpty) {
//                                 return null;
//                               } else {
//                                 return 'required'.tr;
//                               }
//                             },
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.only(top: 15),
//                             child: TextFieldThem.boxBuildTextField(
//                               hintText: 'password'.tr,
//                               controller: _passwordController,
//                               textInputType: TextInputType.text,
//                               obscureText: false,
//                               contentPadding: EdgeInsets.zero,
//                               validators: (String? value) {
//                                 if (value!.isNotEmpty) {
//                                   return null;
//                                 } else {
//                                   return 'required'.tr;
//                                 }
//                               },
//                             ),
//                           ),
//                           Padding(
//                               padding: const EdgeInsets.only(top: 50),
//                               child: ButtonThem.buildButton(
//                                 context,
//                                 title: 'log in'.tr,
//                                 btnHeight: 50,
//                                 btnColor: ConstantColors.primary,
//                                 txtColor: Colors.white,
//                                 onPress: () async {
//                                   // todo
//                                   // if (_formKey.currentState!.validate()) {
//                                   //   Map<String, String> bodyParams = {
//                                   //     'email': _emailController.text.trim(),
//                                   //     'mdp': _passwordController.text,
//                                   //     'user_cat': 'driver',
//                                   //   };
//                                   //   await controller.loginAPI(bodyParams).then((value) {
//                                   //     if (value != null) {
//                                   //       if (value.success == "success") {
//                                   //         Preferences.setString(Preferences.user, jsonEncode(value));
//                                   //
//                                   //         UserData? userData = value.userData;
//                                   //         Preferences.setInt(Preferences.userId, int.parse(userData!.id.toString()));
//                                   //         if (userData.statutVehicule != "yes" || userData.statutVehicule!.isEmpty) {
//                                   //           Get.to(() => VehicleInfoScreen(), duration: const Duration(milliseconds: 400), transition: Transition.rightToLeft);
//                                   //         } else {
//                                   //           Preferences.setBoolean(Preferences.isLogin, true);
//                                   //           Get.offAll(DashBoard(), duration: const Duration(milliseconds: 400), transition: Transition.rightToLeft);
//                                   //         }
//                                   //       } else {
//                                   //         ShowToastDialog.showToast(value.error);
//                                   //       }
//                                   //     }
//                                   //   });
//                                   // }
//                                 },
//                               )),
//                           GestureDetector(
//                             onTap: () {
//                               unfocusAll();
//                               Get.to(ForgotPasswordScreen(),
//                                   duration: const Duration(milliseconds: 400), //duration of transitions, default 1 sec
//                                   transition: Transition.rightToLeft);
//                             },
//                             child: Padding(
//                               padding: const EdgeInsets.only(top: 20),
//                               child: Center(
//                                 child: Text(
//                                   'forgot'.tr,
//                                   style: TextStyle(color: ConstantColors.primary, fontWeight: FontWeight.w600),
//                                 ),
//                               ),
//                             ),
//                           ),
//                           Padding(
//                               padding: const EdgeInsets.only(top: 40),
//                               child: ButtonThem.buildBorderButton(
//                                 context,
//                                 title: 'Login With Phone Number'.tr,
//                                 btnHeight: 50,
//                                 btnColor: Colors.white,
//                                 txtColor: ConstantColors.primary,
//                                 onPress: () {
//                                   unfocusAll();
//                                   Get.to(MobileNumberScreen(isLogin: true),
//                                       duration: const Duration(milliseconds: 400), //duration of transitions, default 1 sec
//                                       transition: Transition.rightToLeft);
//                                 },
//                                 btnBorderColor: ConstantColors.primary,
//                               )),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//       bottomNavigationBar: Container(
//         decoration: const BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage("assets/images/login_bg.png"),
//             fit: BoxFit.cover,
//           ),
//         ),
//         child: Padding(
//             padding: const EdgeInsets.all(20.0),
//             child: Text.rich(
//               textAlign: TextAlign.center,
//               TextSpan(
//                 children: [
//                   TextSpan(
//                     text: 'You don’t have an account yet? '.tr,
//                     style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
//                     recognizer: TapGestureRecognizer()
//                       ..onTap = () {
//                         Get.to(MobileNumberScreen(isLogin: false),
//                             duration: const Duration(milliseconds: 400), //duration of transitions, default 1 sec
//                             transition: Transition.rightToLeft); //transition effect);
//                       },
//                   ),
//                   TextSpan(
//                     text: 'SIGNUP'.tr,
//                     style: TextStyle(fontWeight: FontWeight.bold, color: ConstantColors.primary),
//                     recognizer: TapGestureRecognizer()
//                       ..onTap = () {
//                         Get.to(
//                             MobileNumberScreen(
//                               isLogin: false,
//                             ),
//                             duration: const Duration(milliseconds: 400), //duration of transitions, default 1 sec
//                             transition: Transition.rightToLeft); //transition effect);
//                       },
//                   ),
//                 ],
//               ),
//             )),
//       ),
//     );
//   }
// }
