import 'dart:convert';

import 'package:zocar_driver/helpers/devlog.dart';
import 'package:zocar_driver/seat_sharing/models/ride_details.dart';
import 'package:zocar_driver/seat_sharing/models/saved_layouts.dart';
import 'package:zocar_driver/seat_sharing/models/seat_sharing_rides.dart';
import 'package:zocar_driver/utils/preferences.dart';

import '../../service/api.dart';

class SeatSharingRepo {
  Future<SavedLayoutResponse> getSavedLayouts() async {
    try {
      final driverId = Preferences.getInt(Preferences.userId);
      final response = await http.get(Uri.parse("${API.getSavedLayouts}/$driverId"), headers: API.header);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.safeDecode(response.body);
        return SavedLayoutResponse.fromJson(responseBody);
      }
      return SavedLayoutResponse(status: false, data: []);
    } catch (e) {
      return SavedLayoutResponse(status: false, data: []);
    }
  }

  Future<(bool status, String message)> createSeatSharing(Map<String, dynamic> body) async {
    try {
      final response = await http.post(Uri.parse(API.createSeatSharing), headers: API.header, body: jsonEncode(body));
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.safeDecode(response.body);
        final bool status = responseBody['status'];
        final String message = responseBody['message'];
        return (status, message);
      }
    } catch (e) {
      devlogError("error dfjskdfjdsklfj :$e");
    }
    return (false, "Something went wrong");
  }

  Future<(bool status, String message)> updateSeatSharing(String id, Map<String, dynamic> body) async {
    try {
      final response = await http.post(Uri.parse("${API.updateSeatSharing}/$id"), headers: API.header, body: jsonEncode(body));
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.safeDecode(response.body);
        final bool status = responseBody['status'];
        final String message = responseBody['message'];
        return (status, message);
      }
    } catch (e) {
      devlogError("error dfjskdfdfdfjdsklfj :$e");
    }
    return (false, "Something went wrong");
  }

  Future<(bool status, String message)> cancelSeatSharingRide(String id) async {
    try {
      final response = await http.get(Uri.parse("${API.cancelSeatSharingRide}/$id"), headers: API.header);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.safeDecode(response.body);
        final bool status = responseBody['status'];
        final String message = responseBody['message'];
        return (status, message);
      }
    } catch (e) {
      devlogError("error dfjskddfdfsfjdsklfj :$e");
    }
    return (false, "Something went wrong");
  }

  Future<(bool status, String message)> startSeatSharingRide(String id) async {
    try {
      final response = await http.get(Uri.parse("${API.startSeatSharingRide}/$id"), headers: API.header);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.safeDecode(response.body);
        final bool status = responseBody['status'];
        final String message = responseBody['message'];
        return (status, message);
      }
    } catch (e) {
      devlogError("error dfjskdfjdsdfdfdfsklfj :$e");
    }
    return (false, "Something went wrong");
  }

  Future<(bool status, String message)> completeSeatSharingRide(String id) async {
    try {
      final response = await http.get(Uri.parse("${API.completeSeatSharingRide}/$id"), headers: API.header);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.safeDecode(response.body);
        final bool status = responseBody['status'];
        final String message = responseBody['message'];
        return (status, message);
      }
    } catch (e) {
      devlogError("error dfjdsfaerskdfjdsklfj :$e");
    }
    return (false, "Something went wrong");
  }

  Future<SeatSharingRidesResponse> seatSharingRides() async {
    try {
      final driverId = Preferences.getInt(Preferences.userId);
      final response = await http.get(Uri.parse("${API.seatSharingRides}/$driverId"), headers: API.header);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.safeDecode(response.body);
        return SeatSharingRidesResponse.fromJson(responseBody);
      }
      return SeatSharingRidesResponse(status: false, message: "Something went wrong.!!", data: []);
    } catch (e) {
      return SeatSharingRidesResponse(status: false, message: "Something went wrong.!!", data: []);
    }
  }

  Future<RideDetailsResponse> rideDetails(String rideId) async {
    try {
      final response = await http.get(Uri.parse("${API.seatSharingRideDetails}/$rideId"), headers: API.header);
      if (response.statusCode == 200) {
        Map<String, dynamic> responseBody = json.safeDecode(response.body);
        return RideDetailsResponse.fromJson(responseBody);
      }
      return RideDetailsResponse(status: false, message: "Something went wrong.!!", data: RideDetailsData.fromJson({}));
    } catch (e, st) {
      devlogError("error in ride details : $st");
      return RideDetailsResponse(status: false, message: "Something went wrong.!!", data: RideDetailsData.fromJson({}));
    }
  }
}
