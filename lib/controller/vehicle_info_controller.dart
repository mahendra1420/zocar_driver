import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:get/get.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/model/brand_model.dart';
import 'package:zocar_driver/model/get_vehicle_getegory.dart';
import 'package:zocar_driver/model/model.dart';
import 'package:zocar_driver/model/user_model.dart';
import 'package:zocar_driver/model/vehicle_register_model.dart';
import 'package:zocar_driver/service/api.dart';

import '../model/get_vehicle_data_model.dart' as prefix;
import '../utils/preferences.dart';

class VehicleInfoController extends GetxController {
  UserModel? userModel;

  @override
  void onInit() {
    getUserdata();
    getVehicleCategory();
    super.onInit();
  }

  getUserdata() async {
    userModel = Constant.getUserData();
  }

  RxString categoryId = "".obs;
  RxString brandId = "".obs;
  RxString modelId = "".obs;

  List<VehicleData> vehicleCategoryList = [];

  // RxString brandId = "".obs;
  RxString brandName = "".obs;

  // RxString modelId = "".obs;
  RxString modelName = "".obs;
  RxString color = "".obs;
  RxString registrationNumber = "".obs;

  // RxString categoryId = "".obs;
  RxString categoryName = "".obs;
  RxString carMake = "".obs;
  RxString kmDriven = "".obs;
  RxString milage = "".obs;
  RxString passenger = "".obs;

  void setVehicleData(prefix.VehicleData vehicleData) {
    // IDs (for API calls)
    brandId.value = vehicleData.brand ?? "";
    modelId.value = vehicleData.model ?? "";
    categoryId.value = vehicleData.idTypeVehicule?.toString() ?? "";

    // Text values
    color.value = vehicleData.color ?? "";
    carMake.value = vehicleData.carMake ?? "";
    registrationNumber.value = vehicleData.numberplate ?? "";
    kmDriven.value = vehicleData.km ?? "";
    milage.value = vehicleData.milage ?? "";
    passenger.value = vehicleData.passenger ?? "";

    // Set text fields
    // colorController.text = color.value;
    // numberPlateController.text = registrationNumber.value;
  }

  void setBrandTextFromId() {
    final brand = brandList?.firstWhereOrNull(
      (b) => b.id.toString() == brandId.value,
    );

    if (brand != null && brand.name != null) {
      brandName.value = brand.name ?? "";
    }
  }

  void setModelTextFromId() {
    final model = modelList?.firstWhereOrNull(
      (m) => m.id.toString() == modelId.value,
    );

    if (model != null && model.name != null) {
      modelName.value = model.name ?? "";
    }
  }

  List<BrandData>? brandList;

  List<ModelData>? modelList;

  /// Vehicle profile API
  Future<void> getVehicleDataAPI() async {
    try {
      final response = await http.get(
        Uri.parse("${API.getVehicleData}${Preferences.getInt(Preferences.userId)}"),
        headers: API.header,
      );

      final Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == "success") {
        final model = prefix.GetVehicleDataModel.fromJson(responseBody);
        final vehicleData = model.vehicleData!;

        // STEP 1: Set vehicle data
        setVehicleData(vehicleData);

        // STEP 2: Load category
        await getVehicleCategory();

        // STEP 3: Load brands
        brandList = await getBrand();

        // STEP 4: Set brand text from brandId
        setBrandTextFromId();

        // STEP 5: Load models using brandId
        modelList = await getModel({
          'brand': brandName.value,
          'vehicle_type': categoryId.value,
        });

        // STEP 6: Set model text from modelId
        setModelTextFromId();
      } else {
        ShowToastDialog.showToast('Failed to load vehicle data');
      }
    } catch (e) {
      ShowToastDialog.showToast(e.toString());
    }
  }

  Future<VehicleRegisterModel?> vehicleRegister(Map<String, String> bodyParams) async {
    try {
      // ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.vehicleRegister), headers: API.header, body: jsonEncode(bodyParams));
      log(response.toString());

      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200) {
        ShowToastDialog.closeLoader();
        return VehicleRegisterModel.fromJson(responseBody);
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
      log(e.toString());
    }
    ShowToastDialog.closeLoader();
    return null;
  }

  Future<VehicleData?> getVehicleCategory() async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.get(
        Uri.parse(API.vehicleCategory),
        headers: API.header,
      );
      Map<String, dynamic> responseBody = json.safeDecode(response.body);

      if (response.statusCode == 200) {
        final VehicleCategoryModel getVehicleCategory = VehicleCategoryModel.fromJson(responseBody);

        vehicleCategoryList = getVehicleCategory.vehicleData!;

        update();
        ShowToastDialog.closeLoader();

        return VehicleData.fromJson(responseBody);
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
      log(e.toString());
    }
    ShowToastDialog.closeLoader();
    return null;
  }

  Future<List<BrandData>?> getBrand() async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.get(Uri.parse(API.brand), headers: API.header);
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200 && responseBody['success'] == "success") {
        ShowToastDialog.closeLoader();
        BrandModel model = BrandModel.fromJson(responseBody);
        return model.data!;
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        ShowToastDialog.closeLoader();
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

  Future<List<ModelData>?> getModel(bodyParams) async {
    try {
      ShowToastDialog.showLoader("Please wait");
      final response = await http.post(Uri.parse(API.model), headers: API.header, body: jsonEncode(bodyParams));
      log(response.body);
      Map<String, dynamic> responseBody = json.safeDecode(response.body);
      if (response.statusCode == 200 && responseBody['success'] == "success") {
        ShowToastDialog.closeLoader();
        Model model = Model.fromJson(responseBody);
        return model.data!;
      } else if (response.statusCode == 200 && responseBody['success'] == "Failed") {
        ShowToastDialog.showToast(responseBody['error']);
        ShowToastDialog.closeLoader();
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
}
