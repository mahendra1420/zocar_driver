import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_google_places_hoc081098/google_maps_webservice_places.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/helpers/navigation.dart';
import 'package:zocar_driver/seat_sharing/models/saved_layouts.dart';

import '../models/route_stop.dart';
import '../models/seat.dart';
import '../models/stop_point.dart';
import 'pricing_setup_screen.dart';

class StopPointsScreen extends StatefulWidget {
  final List<Seat> seats;
  final List<RouteStop> stops;
  final DateTime departureTime;
  final String vehicleName;
  final String vehicleNumber;
  final SavedLayout? selectedLayout;

  const StopPointsScreen({
    super.key,
    required this.seats,
    required this.stops,
    required this.departureTime,
    required this.vehicleName,
    required this.vehicleNumber,
    required this.selectedLayout,
  });

  @override
  State<StopPointsScreen> createState() => _StopPointsScreenState();
}

class _StopPointsScreenState extends State<StopPointsScreen> {
  List<Map<String, List<StopPoint>>> stopPointsByStop = [];
  final int minPoints = 1;
  final int maxPoints = 5;

  @override
  void initState() {
    super.initState();
    _initializeStopPoints();
  }

  void _initializeStopPoints() {
    // Initialize stop points for each route stop
    for (var stop in widget.stops) {
      stopPointsByStop.add({stop.id: <StopPoint>[]});
    }
    setState(() {});
  }

  void _addStopPoint(String stopId, int stopIndex, Location loc) async {
    final currentPoints = stopPointsByStop[stopIndex][stopId]!;

    if (currentPoints.length >= maxPoints) {
      ShowToastDialog.showToast("Maximum $maxPoints points allowed per stop");
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    final location = await Constant().searchStopPointLocation(context, location: loc);
    if (location == null) return;

    // Check if this location is already added for this stop
    final isDuplicate = currentPoints.any((point) => point.name.toLowerCase() == location.city.toLowerCase());

    if (isDuplicate) {
      ShowToastDialog.showToast("This location is already added as a stop point");
      return;
    }

    final newPoint = StopPoint(
      stopPointId: DateTime.now().millisecondsSinceEpoch.toString(),
      name: location.city,
      stopId: stopId,
      latitude: location.latLng.latitude,
      longitude: location.latLng.longitude,
      type: StopPointType.both, // Default to both pickup and drop
    );

    setState(() {
      currentPoints.add(newPoint);
    });
  }

  void _removeStopPoint(String stopId, int stopIndex, int pointIndex) {
    final currentPoints = stopPointsByStop[stopIndex][stopId]!;

    if (currentPoints.length <= minPoints) {
      ShowToastDialog.showToast("Minimum $minPoints point required per stop");
      return;
    }

    setState(() {
      currentPoints.removeAt(pointIndex);
    });
  }

  void _updateStopPointType(String stopId, int stopIndex, int pointIndex, StopPointType type) {
    setState(() {
      stopPointsByStop[stopIndex][stopId]![pointIndex].type = type;
    });
  }

  bool _validateStopPoints() {
    for (int i = 0; i < widget.stops.length; i++) {
      final stop = widget.stops[i];
      final points = stopPointsByStop[i][stop.id]!;

      if (points.length < minPoints) {
        ShowToastDialog.showToast("Add at least $minPoints point for ${stop.name}", position: EasyLoadingToastPosition.bottom);
        return false;
      }

      if (points.length > maxPoints) {
        ShowToastDialog.showToast("Maximum $maxPoints points allowed for ${stop.name}", position: EasyLoadingToastPosition.bottom);
        return false;
      }
    }
    return true;
  }

  void _proceedToNextScreen() {
    if (!_validateStopPoints()) return;

    // Create updated stops with stop points
    List<RouteStop> updatedStops = [];

    for (int i = 0; i < widget.stops.length; i++) {
      final stop = widget.stops[i];
      final points = stopPointsByStop[i][stop.id]!;

      updatedStops.add(RouteStop(
        id: stop.id,
        stopId: stop.stopId,
        name: stop.name,
        latitude: stop.latitude,
        longitude: stop.longitude,
        order: stop.order,
        stopPoints: points,
      ));
    }

    context.push(PricingSetupScreen(
      seats: widget.seats,
      stops: updatedStops,
      departureTime: widget.departureTime,
      vehicleName: widget.vehicleName,
      vehicleNumber: widget.vehicleNumber,
      selectedLayout: widget.selectedLayout,
    ));
  }

  String _getStopPointTypeText(StopPointType type) {
    switch (type) {
      case StopPointType.pickup:
        return 'Pickup Only';
      case StopPointType.drop:
        return 'Drop Only';
      case StopPointType.both:
        return 'Pickup & Drop';
    }
  }

  Color _getStopPointTypeColor(StopPointType type) {
    switch (type) {
      case StopPointType.pickup:
        return Colors.green;
      case StopPointType.drop:
        return Colors.red;
      case StopPointType.both:
        return Colors.blue;
    }
  }

  Widget _buildStopPointCard(String stopId, int stopIndex, int pointIndex, StopPoint point) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        point.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStopPointTypeColor(point.type).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _getStopPointTypeColor(point.type)),
                        ),
                        child: Text(
                          _getStopPointTypeText(point.type),
                          style: TextStyle(
                            color: _getStopPointTypeColor(point.type),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<StopPointType>(
                  onSelected: (type) => _updateStopPointType(stopId, stopIndex, pointIndex, type),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: StopPointType.pickup,
                      child: Text('Pickup Only'),
                    ),
                    const PopupMenuItem(
                      value: StopPointType.drop,
                      child: Text('Drop Only'),
                    ),
                    const PopupMenuItem(
                      value: StopPointType.both,
                      child: Text('Pickup & Drop'),
                    ),
                  ],
                  child: const Icon(Icons.more_vert),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeStopPoint(stopId, stopIndex, pointIndex),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopSection(RouteStop stop, int stopIndex) {
    final stopId = stop.id;
    final location = Location(lat: stop.latitude, lng: stop.longitude);
    final points = stopPointsByStop[stopIndex][stopId]!;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stop.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "(${stop.order == 0 ? "From" : (stop.order == widget.stops.length - 1) ? "To" : 'Stop ${stop.order}'})",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: points.length >= minPoints ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${points.length}/$maxPoints Points',
                    style: TextStyle(
                      color: points.length >= minPoints ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (points.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  children: [
                    Icon(Icons.location_off, color: Colors.grey[400], size: 48),
                    const SizedBox(height: 8),
                    Text(
                      'No stop points added yet',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add at least $minPoints point to continue',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: points.asMap().entries.map((entry) {
                  final pointIndex = entry.key;
                  final point = entry.value;
                  return _buildStopPointCard(stopId, stopIndex, pointIndex, point);
                }).toList(),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: points.length < maxPoints ? () => _addStopPoint(stopId, stopIndex, location) : null,
                icon: const Icon(Icons.add_location),
                label: Text(
                  points.length < maxPoints ? 'Add Stop Point' : 'Maximum Points Added',
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stop Points Setup'),
        centerTitle: true,
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.blue),
                      const SizedBox(height: 8),
                      const Text(
                        'Add Specific Pickup/Drop Points',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add $minPoints-$maxPoints specific locations for each stop where passengers can be picked up or dropped off.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: widget.stops.length,
                  itemBuilder: (context, index) {
                    return _buildStopSection(widget.stops[index], index);
                  },
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _proceedToNextScreen,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Next: Set Pricing',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
