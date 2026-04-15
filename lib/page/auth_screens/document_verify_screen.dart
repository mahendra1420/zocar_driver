import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/controller/document_upload_contoller.dart';
import 'package:zocar_driver/helpers/app_bg.dart';
import 'package:zocar_driver/model/documets.dart';
import 'package:zocar_driver/page/auth_screens/login_screen.dart';
import 'package:zocar_driver/themes/button_them.dart';
import 'package:zocar_driver/themes/constant_colors.dart';
import 'package:zocar_driver/themes/responsive.dart';

import '../../controller/main_page_controller.dart';
import '../main_page.dart';

class DocumentVerifyScreen extends StatelessWidget {
  final bool fromOtp;
  final bool backToLogin;

  DocumentVerifyScreen({super.key, required this.fromOtp, required this.backToLogin});

  @override
  Widget build(BuildContext context) {
    return GetX<DocumentController>(
      init: DocumentController(),
      builder: (controller) {
        return AppBg(
          child: SafeArea(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: WillPopScope(
                onWillPop: () async {
                  if (fromOtp) {
                    if (backToLogin) {
                      Get.offAll(() => LoginScreen());
                    }
                    return true;
                  } else {
                    Get.back();
                    return true;
                  }
                },
                child: controller.isLoading.value
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsetsGeometry.only(top: 8),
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
                            SizedBox(
                              height: Responsive.height(2, context),
                            ),
                            Text(
                              'Add Verification Document'.tr,
                              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, letterSpacing: 1.2, fontSize: 20),
                            ),
                            SizedBox(
                              height: Responsive.height(2, context),
                            ),
                            Expanded(
                              child: ListView.builder(
                                itemCount: controller.rideList.length,
                                // shrinkWrap: true,
                                // physics: const AlwaysScrollableScrollPhysics(),
                                // physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  return Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              controller.rideList[index].title.toString(),
                                              style: const TextStyle(color: Colors.black),
                                            ),
                                          ),
                                          ButtonThem.buildButton(
                                            context,
                                            title: 'upload'.tr,
                                            btnHeight: 32,
                                            btnWidthRatio: 0.25,
                                            btnColor: ConstantColors.primary,
                                            txtColor: Colors.white,
                                            onPress: () {
                                              buildBottomSheet(context, controller, index, controller.rideList[index].id.toString());
                                            },
                                          ),
                                        ],
                                      ),
                                      controller.imageList.isNotEmpty
                                          ? controller.imageList[index].isNotEmpty
                                              ? Image.file(
                                                  File(controller.imageList[index]),
                                                  height: Responsive.height(25, context),
                                                  width: Responsive.width(90, context),
                                                  fit: BoxFit.cover,
                                                )
                                              : Container()
                                          : Container()
                                    ],
                                  );
                                },
                              ),
                            ),
                            SizedBox(
                              height: Responsive.height(1, context),
                            ),
                          ],
                        ),
                      ),
              ),
              bottomNavigationBar: Container(
                color: Colors.transparent,
                height: 80,
                width: Responsive.width(100, context),
                child: Center(
                  child: ButtonThem.buildButton(
                    context,
                    title: 'next'.tr,
                    btnHeight: 45,
                    btnWidthRatio: 0.8,
                    btnColor: ConstantColors.primary,
                    txtColor: Colors.white,
                    onPress: () {
                      log(controller.document.length.toString());
                      log(controller.rideList.length.toString());
                      if (controller.document.length == controller.rideList.length) {
                        // devlog("${controller.imageList.map((element) => element).toList()}");
                        // devlog("${controller.document.map((element) => element.toJson()).toList()}");

                        controller.uploadProfile().then((value) {
                          if (value != null) {
                            // Get.offAll(LoginScreen());
                            buildAlertSendInformation(context);
                          }
                        });
                      } else {
                        ShowToastDialog.showToast('Please select All Documents'.tr);
                      }
                    },
                  ),
                ),
              ),
              floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
            ),
          ),
        );
      },
    );
  }

  buildBottomSheet(BuildContext context, DocumentController controller, int index, String documentId) {
    return showModalBottomSheet(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle Bar
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),

                // Options
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Camera Option
                    Expanded(
                      child: InkWell(
                        onTap: () => pickFile(controller, source: ImageSource.camera, index: index, documentId: documentId),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: ConstantColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: ConstantColors.primary.withOpacity(0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: ConstantColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 32,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "Camera".tr,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: ConstantColors.primary,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Gallery Option
                    Expanded(
                      child: InkWell(
                        onTap: () => pickFile(controller, source: ImageSource.gallery, index: index, documentId: documentId),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: ConstantColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: ConstantColors.primary.withOpacity(0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: ConstantColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.photo_library_rounded,
                                  size: 32,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "Gallery".tr,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: ConstantColors.primary,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  final ImagePicker _imagePicker = ImagePicker();

  Future pickFile(DocumentController controller, {required ImageSource source, required int index, required String documentId}) async {
    try {
      XFile? image = await _imagePicker.pickImage(source: source, maxHeight: 300, maxWidth: 300);
      if (image != null) {
        controller.imageList.removeAt(index);
        controller.imageList.insert(index, image.path);

        Documents document = Documents(documentId: documentId, attachmentIndex: index.toString());
        if (index < controller.document.length) {
          controller.document.removeAt(index);
          controller.document.insert(index, document);
        } else {
          controller.document.add(document);
        }
        Get.back();
      }
    } on PlatformException catch (e) {
      ShowToastDialog.showToast("${"Failed to Pick".tr} : \n $e");
    } catch (e) {
      ShowToastDialog.showToast("${"Failed to Pick".tr}: \n $e");
    }
  }

  buildAlertSendInformation(
    BuildContext context,
  ) {
    return Get.defaultDialog(
      radius: 6,
      title: "",
      titleStyle: const TextStyle(fontSize: 0.0),
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.asset(
                "assets/images/green_checked.png",
                height: 100,
                width: 100,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Text(
                "${"Your information send well. We will treat them and inform you after the treatment.".tr} ${"Your account will be active after validation of your information.".tr}",
                textAlign: TextAlign.center,
                softWrap: true,
                style: const TextStyle(color: Colors.black54),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            ButtonThem.buildButton(context, title: "Close".tr, btnHeight: 40, btnWidthRatio: 0.6, btnColor: ConstantColors.primary, txtColor: Colors.white, onPress: () {
              try {
                final ctr = Get.find<MainPageController>();
                ctr.selectedDrawerIndex.value = 0;
              } catch (e) {}
              Get.offAll(MainPage());
            }),
          ],
        ),
      ),
    );
  }
}
