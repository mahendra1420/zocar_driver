import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/controller/vehicle_info_controller.dart';
import 'package:zocar_driver/helpers/app_bg.dart';
import 'package:zocar_driver/helpers/devlog.dart';
import 'package:zocar_driver/helpers/is_empty_or_null_exxt.dart';
import 'package:zocar_driver/helpers/loader.dart';
import 'package:zocar_driver/helpers/widget_binding.dart';
import 'package:zocar_driver/model/brand_model.dart';
import 'package:zocar_driver/model/model.dart';
import 'package:zocar_driver/page/auth_screens/add_profile_photo_screen.dart';
import 'package:zocar_driver/page/auth_screens/login_screen.dart';
import 'package:zocar_driver/themes/constant_colors.dart';
import 'package:zocar_driver/themes/responsive.dart';
import 'package:zocar_driver/themes/text_field_them.dart';

import '../../controller/main_page_controller.dart';
import 'document_verify_screen.dart';

class VehicleInfoScreen extends StatefulWidget {
  VehicleInfoScreen({super.key, this.backToLogin = false});

  final bool backToLogin;

  @override
  State<VehicleInfoScreen> createState() => _VehicleInfoScreenState();
}

class _VehicleInfoScreenState extends State<VehicleInfoScreen> {
  final ctr = Get.put(VehicleInfoController());

  final GlobalKey<FormState> _formKey = GlobalKey();
  final TextEditingController brandController = TextEditingController();
  final TextEditingController modelController = TextEditingController();
  final TextEditingController colorController = TextEditingController();
  final TextEditingController carMakeController = TextEditingController();
  final TextEditingController millageController = TextEditingController();
  final TextEditingController kmDrivenController = TextEditingController();
  final TextEditingController numberPlateController = TextEditingController();
  final TextEditingController numberOfPassengersController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widgetBinding((_) async {
      await ctr.getVehicleDataAPI();
      brandController.text = ctr.brandName.value;
      modelController.text = ctr.modelName.value;
      colorController.text = ctr.color.value;
      carMakeController.text = ctr.carMake.value;
      millageController.text = ctr.milage.value;
      kmDrivenController.text = ctr.kmDriven.value;
      numberPlateController.text = ctr.registrationNumber.value;
      numberOfPassengersController.text = ctr.passenger.value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBg(
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: WillPopScope(
            onWillPop: () async {
              if (widget.backToLogin) {
                Get.offAll(() => LoginScreen());
              }
              return true;
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 20,
                      ),
                      child: InkWell(
                        onTap: () {
                          this.ctr.getVehicleCategory();
                        },
                        child: Text(
                          'Enter your vehicle information'.tr,
                          style: const TextStyle(fontSize: 22, color: Colors.black, letterSpacing: 1.5, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: SizedBox(
                        height: Responsive.height(18, context),
                        child: ctr.vehicleCategoryList.isEmpty
                            ? Center(child: CupertinoActivityIndicator())
                            : ListView.builder(
                                itemCount: ctr.vehicleCategoryList.length,
                                scrollDirection: Axis.horizontal,
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  return Obx(
                                    () => Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: GestureDetector(
                                        onTap: () {
                                          this.ctr.categoryId.value = this.ctr.vehicleCategoryList[index].id.toString();
                                        },
                                        child: Container(
                                          width: 120,
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                          decoration: BoxDecoration(
                                              color: this.ctr.categoryId.value == this.ctr.vehicleCategoryList[index].id.toString()
                                                  ? ConstantColors.primary
                                                  : Colors.black.withOpacity(0.08),
                                              borderRadius: BorderRadius.circular(6)),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                            children: [
                                              ClipRRect(
                                                borderRadius: BorderRadiusGeometry.circular(10),
                                                child: this.ctr.vehicleCategoryList[index].image.isEmptyOrNull
                                                    ? Image.asset(
                                                        "assets/images/appIcon.png",
                                                        fit: BoxFit.fill,
                                                        width: 100,
                                                        height: Responsive.height(10, context),
                                                      )
                                                    : CachedNetworkImage(
                                                        imageUrl: this.ctr.vehicleCategoryList[index].image.toString(),
                                                        fit: BoxFit.fill,
                                                        width: 100,
                                                        height: Responsive.height(10, context),
                                                        placeholder: (context, url) => Constant.loader(),
                                                        errorWidget: (context, url, error) => const Icon(Icons.image),
                                                      ),
                                              ),
                                              Text(
                                                this.ctr.vehicleCategoryList[index].libelle.toString(),
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    color: this.ctr.categoryId.value == this.ctr.vehicleCategoryList[index].id.toString() ? Colors.white : Colors.black,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 8,
                            ),
                            InkWell(
                              onTap: () {
                                this.ctr.getBrand().then((value) {
                                  if (value?.isNotEmpty ?? false) {
                                    brandDialog(context, value);
                                  } else {
                                    ShowToastDialog.showToast("Brands not found. Please contact administrator");
                                  }
                                });
                              },
                              child: TextFieldThem.boxBuildTextField(
                                hintText: 'Brand'.tr,
                                hintAsLabel: true,
                                controller: brandController,
                                textInputType: TextInputType.text,
                                maxLength: 20,
                                enabled: false,
                                contentPadding: EdgeInsets.zero,
                                validators: (String? value) {
                                  if (value!.isNotEmpty) {
                                    return null;
                                  } else {
                                    return 'required'.tr;
                                  }
                                },
                              ),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            InkWell(
                              onTap: () {
                                if (this.ctr.categoryId.value.isNotEmpty) {
                                  if (brandController.text.isNotEmpty) {
                                    Map<String, String> bodyParams = {
                                      'brand': brandController.text,
                                      'vehicle_type': this.ctr.categoryId.value,
                                    };
                                    this.ctr.getModel(bodyParams).then((value) {
                                      if (value != null && value.isNotEmpty) {
                                        modelDialog(context, value);
                                      } else {
                                        ShowToastDialog.showToast("Car Model not Found.".tr);
                                      }
                                    });
                                  } else {
                                    ShowToastDialog.showToast("Please select brand".tr);
                                  }
                                } else {
                                  ShowToastDialog.showToast('Please select Vehicle Type'.tr);
                                }
                              },
                              child: TextFieldThem.boxBuildTextField(
                                hintAsLabel: true,
                                hintText: 'Model'.tr,
                                controller: modelController,
                                textInputType: TextInputType.text,
                                enabled: false,
                                maxLength: 20,
                                contentPadding: EdgeInsets.zero,
                                validators: (String? value) {
                                  if (value!.isNotEmpty) {
                                    return null;
                                  } else {
                                    return 'required'.tr;
                                  }
                                },
                              ),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            TextFieldThem.boxBuildTextField(
                              hintAsLabel: true,
                              hintText: 'Color'.tr,
                              controller: colorController,
                              textInputType: TextInputType.emailAddress,
                              maxLength: 20,
                              contentPadding: EdgeInsets.zero,
                              validators: (String? value) {
                                if (value!.isNotEmpty) {
                                  return null;
                                } else {
                                  return 'required'.tr;
                                }
                              },
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            InkWell(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: Text("Select Year".tr),
                                      content: SizedBox(
                                        // Need to use container to add size constraint.
                                        width: 300,
                                        height: 300,
                                        child: YearPicker(
                                          firstDate: DateTime(DateTime.now().year - 30, 1),
                                          lastDate: DateTime(DateTime.now().year, 1),
                                          initialDate: DateTime(DateTime.now().year, 1),
                                          selectedDate: DateTime(DateTime.now().year, 1),
                                          onChanged: (DateTime dateTime) {
                                            // close the dialog when year is selected.
                                            carMakeController.text = dateTime.year.toString();
                                            Get.back();
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: TextFieldThem.boxBuildTextField(
                                  hintAsLabel: true,
                                  hintText: 'Car Registration year'.tr,
                                  controller: carMakeController,
                                  textInputType: TextInputType.number,
                                  maxLength: 40,
                                  enabled: false,
                                  contentPadding: EdgeInsets.zero,
                                  validators: (String? value) {
                                    if (value!.isNotEmpty) {
                                      return null;
                                    } else {
                                      return 'required'.tr;
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            TextFieldThem.boxBuildTextField(
                              hintAsLabel: true,
                              hintText: 'Millage'.tr,
                              controller: millageController,
                              textInputType: TextInputType.number,
                              maxLength: 9,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              contentPadding: EdgeInsets.zero,
                              validators: (String? value) {
                                if (value!.isNotEmpty) {
                                  return null;
                                } else {
                                  return 'required'.tr;
                                }
                              },
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            TextFieldThem.boxBuildTextField(
                              hintAsLabel: true,
                              hintText: 'KM Driven'.tr,
                              controller: kmDrivenController,
                              textInputType: TextInputType.number,
                              maxLength: 9,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              contentPadding: EdgeInsets.zero,
                              validators: (String? value) {
                                if (value!.isNotEmpty) {
                                  return null;
                                } else {
                                  return 'required'.tr;
                                }
                              },
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            TextFieldThem.boxBuildTextField(
                              hintAsLabel: true,
                              hintText: 'Number Plate'.tr,
                              controller: numberPlateController,
                              textInputType: TextInputType.text,
                              maxLength: 40,
                              capitalization: TextCapitalization.characters,
                              contentPadding: EdgeInsets.zero,
                              validators: (String? value) {
                                if (value!.isNotEmpty) {
                                  return null;
                                } else {
                                  return 'required'.tr;
                                }
                              },
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: TextFieldThem.boxBuildTextField(
                                hintAsLabel: true,
                                hintText: 'Number Of Passengers'.tr,
                                controller: numberOfPassengersController,
                                textInputType: TextInputType.text,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                maxLength: 5,
                                contentPadding: EdgeInsets.zero,
                                validators: (String? value) {
                                  if (value!.isNotEmpty) {
                                    return null;
                                  } else {
                                    return 'required'.tr;
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ConstantColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                          shadowColor: ConstantColors.primary.withOpacity(0.3),
                        ),
                        child: Text("PROCEED"),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            if (this.ctr.categoryId.value.isNotEmpty) {
                              Map<String, String> bodyParams1 = {
                                "brand": this.ctr.brandId.value,
                                "model": this.ctr.modelId.value,
                                "color": colorController.text,
                                "carregistration": numberPlateController.text.toUpperCase(),
                                "passenger": numberOfPassengersController.text,
                                "id_driver": this.ctr.userModel!.userData!.id.toString(),
                                "id_categorie_vehicle": this.ctr.categoryId.value,
                                "car_make": carMakeController.text,
                                "milage": millageController.text,
                                "km_driven": kmDrivenController.text,
                              };
                              log(bodyParams1.toString());
                              showLoader(context);
                              var value;
                              try {
                                value = await this.ctr.vehicleRegister(bodyParams1);
                              } catch (e) {}

                              if (value != null) {
                                if (value.success == "Success" || value.success == "success") {
                                  // if (backToLogin) {

                                  try {
                                    final ctr = Get.find<MainPageController>();
                                    ctr.isActive.value = false;
                                    await ctr.getUsrData();
                                  } catch (e) {
                                    devlogError("dljafahldfhasdfhsakdf");
                                  }
                                  hideLoader();
                                  await 100.milliseconds;
                                  if (widget.backToLogin) {
                                    Get.to(() => AddProfilePhotoScreen(
                                          fromOtp: false,
                                          backToLogin: widget.backToLogin,
                                        ));
                                  } else {
                                    Get.to(DocumentVerifyScreen(fromOtp: false, backToLogin: widget.backToLogin));
                                  }
                                  // } else {
                                  //   try {
                                  //     final ctr = Get.find<DashBoardController>();
                                  //     ctr.selectedDrawerIndex.value = 0;
                                  //     Get.offAll(() => DashBoard());
                                  //   } catch (e) {}
                                  // }
                                } else {
                                  hideLoader();
                                  ShowToastDialog.showToast(value.error);
                                }
                              }
                              hideLoader();
                              //Get.to(AddProfilePhotoScreen());
                            } else {
                              ShowToastDialog.showToast("Please select vehicle type".tr);
                            }
                          }
                        },
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  brandDialog(BuildContext context, List<BrandData>? brandList) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Brand list'),
            content: SizedBox(
              height: 300.0, // Change as per your requirement
              width: 300.0, // Change as per your requirement
              child: brandList!.isEmpty
                  ? Container()
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: brandList.length,
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          title: InkWell(
                              onTap: () {
                                brandController.text = brandList[index].name.toString();
                                ctr.brandId.value = brandList[index].id.toString();
                                modelController.clear();
                                Get.back();
                              },
                              child: Text(brandList[index].name.toString())),
                        );
                      },
                    ),
            ),
          );
        });
  }

  modelDialog(BuildContext context, List<ModelData>? brandList) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Model list'),
            content: SizedBox(
              height: 300.0, // Change as per your requirement
              width: 300.0, // Change as per your requirement
              child: brandList!.isEmpty
                  ? Container()
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: brandList.length,
                      itemBuilder: (BuildContext context, int index) {
                        return ListTile(
                          title: InkWell(
                              onTap: () {
                                modelController.text = brandList[index].name.toString();
                                ctr.modelId.value = brandList[index].id.toString();

                                Get.back();
                              },
                              child: Text(brandList[index].name.toString())),
                        );
                      },
                    ),
            ),
          );
        });
  }
}
