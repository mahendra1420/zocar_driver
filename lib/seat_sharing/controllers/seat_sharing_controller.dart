import 'package:get/get.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/seat_sharing/repo/seat_sharing_repo.dart';

import '../models/saved_layouts.dart';
import '../models/seat_sharing_rides.dart';

class SeatSharingController extends GetxController {
  final repo = SeatSharingRepo();

  SeatSharingRidesResponse? get seatSharingRidesResponse => _seatSharingRidesResponse;
  SeatSharingRidesResponse? _seatSharingRidesResponse;

  List<SeatSharingRideData> get ridesList => seatSharingRidesResponse?.data ?? [];

  getAllRides() async {
    final res = await repo.seatSharingRides();
    if (res.status) {
      _seatSharingRidesResponse = res;
    } else {
      ShowToastDialog.showToast(res.message);
    }
    update();
  }

  ///
  ///

  SavedLayoutResponse? get savedLayoutResponse => _savedLayoutResponse;
  SavedLayoutResponse? _savedLayoutResponse;

  List<SavedLayout> get savedLayouts => savedLayoutResponse?.data ?? [];

  Future<void> getSavedLayouts() async {
    final res = await repo.getSavedLayouts();
    if (res.status) {
      _savedLayoutResponse = res;
    } else {
      ShowToastDialog.showToast("Something went wrong.!");
    }
    update();
  }
}
