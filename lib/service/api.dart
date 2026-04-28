import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as h;
import 'package:zocar_driver/utils/preferences.dart';

import '../helpers/devlog.dart';

extension SafeDecode on JsonCodec {
  dynamic safeDecode(String value) {
    try {
      return json.decode(value);
    } catch (e) {
      return <String, dynamic>{};
    }
  }
}

class http {

  static void _log(String method, Uri url, var headers, Object? body, h.Response response) {
    final bodyString = body != null ? "📨 Body: $body" : "";
    final responseBody = response.body;

    devlog(
        "-----------------------------------------------------------------------------------\n"
            "📡 Request: $method $url \n"
            "📨 Headers: ${headers} \n"
            "$bodyString \n"
            "✅ Status: ${response.statusCode} \n"
            "📦 Response: ${(responseBody.toString().length > 5000) ? responseBody.toString().substring(0, 5000) : responseBody.toString()} \n"
            "-----------------------------------------------------------------------------------\n",
        name: "[ API LOG ]");
  }

  static Future<h.Response> get(Uri url, {Map<String, String>? headers}) async {
    final response = await h.get(url, headers: headers);
    _log("GET", url,headers, null, response);
    return response;
  }

  static Future<h.Response> post(Uri url, {Map<String, String>? headers, Object? body, Encoding? encoding}) async {
    final response = await h.post(url, headers: headers, body: body, encoding: encoding);
    _log("POST", url,headers, body, response);
    return response;
  }
}

class API {
  // static const baseUrl = "https://admin.zocar.co.in/api/v1/"; // live
  // static const apiKey = "base64:Da/G9umZfVYh0mNBY1P5td1gFQ0Xq8KeNecT2GNf/nk="; //live
  static const apiKey = "base64:Z6YdVQ1qBHOK/px2+WtJfr6EHLPvRpKjjUF41E3jgOA=";//staging
  static const baseUrl = "https://devadmin.zocar.co.in/api/v1/"; //staging



  static Map<String, String> authheader = {
    HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
    'apikey': apiKey,
  };

  static Map<String, String> header = {
    HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
    'apikey': apiKey,
    'accesstoken': Preferences.getString(Preferences.accesstoken)
  };

  static const versionCheck = "${baseUrl}check-force-update";
  static const userSignUP = "${baseUrl}user";
  static const userLogin = "${baseUrl}user-login";
  static const userLoginOtp = "${baseUrl}login/otp";
  static const userLoginVerifyOtp = "${baseUrl}verify/login/otp";
  static const getProfileByPhone = "${baseUrl}profilebyphone";
  static const getExistingUserOrNot = "${baseUrl}existing-user";
  static const sendResetPasswordOtp = "${baseUrl}reset-password-otp";
  static const getCustomer = "${baseUrl}users";
  static const getZones = "${baseUrl}zone";

  static const resetPasswordOtp = "${baseUrl}resert-password";

  static const updatePreName = "${baseUrl}user-pre-name";
  static const updateLastName = "${baseUrl}user-name";

  static const updateLocation = "${baseUrl}update-position";
  static const contactUs = "${baseUrl}contact-us";
  static const changeStatus = "${baseUrl}change-status";
  static const updateToken = "${baseUrl}update-fcm";
  static const feelSafeAtDestination = "${baseUrl}feel-safe";
  static const conformPaymentByCash = "${baseUrl}payment-by-cash";
  static const getFcmToken = "${baseUrl}fcm-token";
  static const getRideReview = "${baseUrl}get-ride-review";

  static const userUpdateProfile = "${baseUrl}update-user-photo";
  static const documentList = "${baseUrl}documents";
  static const getDriverUploadedDocument = "${baseUrl}driver-documents";
  static const driverDocumentAdd = "${baseUrl}driver-documents-add";
  static const driverDocumentUpdate = "${baseUrl}driver-documents-update";

  // static const conformRide = "${baseUrl}confirm-requete";
  static const driverRidesById = "${baseUrl}driver-rides-by-id";
  // static const rejectRide = "${baseUrl}set-rejected-requete";

  static const updateUserName = "${baseUrl}user-name";
  static const updateUserPhone = "${baseUrl}user-phone";
  static const updateUserEmail = "${baseUrl}update-user-email";
  static const changePassword = "${baseUrl}update-user-mdp";
  static const walletHistory = "${baseUrl}wallet-history";

  static const userLicence = "${baseUrl}update-user-licence";
  static const userRoadWorthyDoc = "${baseUrl}update-user-roadworthy";
  static const userCarServiceBook = "${baseUrl}update-user-carservice";
  static const getCarServiceBook = "${baseUrl}car-service-book?id_driver=";

  static const bookRides = "${baseUrl}requete-register";
  static const onRideRequest = "${baseUrl}onride-requete";
  static const getConformRide = "${baseUrl}requete-confirm";
  static const getOnRide = "${baseUrl}requete-onride";
  static const getCompletedRide = "${baseUrl}requete-complete";
  // static const setCompleteRequest = "${baseUrl}complete-requete";
  static const getRejectRequest = "${baseUrl}requete-reject";

  static const getVehicleData = "${baseUrl}vehicle-driver?id_driver=";

  static const uploadCarServiceBook = "${baseUrl}car-service";

  static const updateVBrand = "${baseUrl}update-vehicle-brand";

  static const updateVColors = "${baseUrl}update-vehicle-color";
  static const updateVNoPlate = "${baseUrl}update-vehicle-numberplate";
  static const updateVModel = "${baseUrl}update-vehicle-model";
  static const categoryVModel = "${baseUrl}update-Vehicle-category";

  static const vehicleRegister = "${baseUrl}vehicle";
  static const vehicleCategory = "${baseUrl}Vehicle-category";

  static const driverAllRides = "${baseUrl}driver-all-rides";
  static const newRide = "${baseUrl}requete";
  static const brand = "${baseUrl}brand";
  static const model = "${baseUrl}model";
  static const bankDetails = "${baseUrl}bank-details";
  static const addBankDetails = "${baseUrl}add-bank-details";
  static const withdrawalsRequest = "${baseUrl}withdrawals";
  static const withdrawalsList = "${baseUrl}withdrawals-list";

  static const addReview = "${baseUrl}user-note";
  static const addComplaint = "${baseUrl}complaints";
  static const getComplaint = "${baseUrl}complaintsList";

  static const getLanguage = "${baseUrl}language";
  static const deleteUser = "${baseUrl}user-delete?user_id=";
  static const settings = "${baseUrl}settings";
  static const privacyPolicy = "${baseUrl}privacy-policy";
  static const termsOfCondition = "${baseUrl}terms-of-condition";
  static const rideOtpVerify = "${baseUrl}otp_verify";
  static const reGenerateOtp = "${baseUrl}otp";

  static const rideDetails = "${baseUrl}ridedetails";

  static const getPaymentMethod = "${baseUrl}payment-method";
  static const amount = "${baseUrl}amount";
  static const paymentSetting = "${baseUrl}payment-settings";
  static const payRequestCash = "${baseUrl}payment-by-cash";

  static const driverDetails = "${baseUrl}driver";

  //Parcel Service
  static const parcelContirm = "${baseUrl}parcel-confirm";
  static const parcelOnride = "${baseUrl}parcel-onride";
  static const parcelComplete = "${baseUrl}parcel-complete";
  static const parcelRejected = "${baseUrl}parcel-rejected";
  static const parcelSearch = "${baseUrl}search-driver-parcel-order";
  static const getDriverParcel = "${baseUrl}get-driver-parcel-orders";
  static const getParcelDetails = "${baseUrl}get-parcel-detail";
  static const getBannerAdvertisement = "${baseUrl}banner_advertisement";

  /// [seat sharing]
  static const getSavedLayouts = "${baseUrl}driver-vehicle-layout";
  static const createSeatSharing = "${baseUrl}seat-sharing-request";
  static const updateSeatSharing = "${baseUrl}update-ride-detail";
  static const cancelSeatSharingRide = "${baseUrl}cancel-ride";
  static const startSeatSharingRide = "${baseUrl}start-ride";
  static const completeSeatSharingRide = "${baseUrl}complete-ride";
  static const seatSharingRides = "${baseUrl}driver-ride-list";
  static const seatSharingRideDetails = "${baseUrl}new-driver-ride-detail";

  static const rentalCalculate = "${baseUrl}rental/calculate";

  /// After 18-3-2026 update,functionality changes, Api changes and add new Api
  static const conformRide = "${baseUrl}accept-requete";
  static const setCompleteRequest = "${baseUrl}complete-requete-v2";
  static const setExtraAmount = "${baseUrl}set_extra_amount";
  static const advancePayment = "${baseUrl}payments/razorpay/advancePaymentOrderId";
  static const rejectRide = "${baseUrl}ride-rejected-by-driver";
  static const payRequestWallet = "${baseUrl}payment-by-wallet";
  static const razorpayQrCode = "https://api.razorpay.com/v1/payments/qr_codes";
  static const wallet = "${baseUrl}wallet";
  static const payRequestCashNew = "${baseUrl}payment-by-cash-new";
  static const rideInvoice = "${baseUrl}ride-driver-invoice";


}
