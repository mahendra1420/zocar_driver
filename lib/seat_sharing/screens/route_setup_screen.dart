import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zocar_driver/constant/constant.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/helpers/navigation.dart';
import 'package:zocar_driver/seat_sharing/models/saved_layouts.dart';
import 'package:zocar_driver/seat_sharing/screens/stop_points_screen.dart';

import '../models/route_stop.dart';
import '../models/seat.dart';

class RouteSetupScreen extends StatefulWidget {
  final List<Seat> seats;
  final String vehicleName;
  final String vehicleNumber;
  final SavedLayout? selectedLayout;

  const RouteSetupScreen({
    super.key,
    required this.seats,
    required this.vehicleName,
    required this.vehicleNumber,
    required this.selectedLayout,
  });

  @override
  State<RouteSetupScreen> createState() => _RouteSetupScreenState();
}

class _RouteSetupScreenState extends State<RouteSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  CitySearchPrediction? fromLocation;

  CitySearchPrediction? toLocation;
  List<RouteStop> stops = [];
  DateTime selectedDateTime = DateTime.now().add(Duration(hours: 1));
  final _fromLocationCtr = TextEditingController();
  final _toLocationCtr = TextEditingController();

  void _addStop() async {
    if (fromLocation == null || toLocation == null) {
      ShowToastDialog.showToast("First enter from and to location");
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final city = await Constant().searchCityLocation(context, types: ['(cities)']);
    if (city == null) return;

    final stopAvailable = stops.map((e) => e.name).contains(city.city);
    if (stopAvailable) {
      ShowToastDialog.showToast("Stop already exists.!");
      return;
    }
    if (fromLocation?.city == city.city) {
      ShowToastDialog.showToast("Stop already exists as from location!");
      return;
    }
    if (toLocation?.city == city.city) {
      ShowToastDialog.showToast("Stop already exists as to location!");
      return;
    }

    stops.add(RouteStop(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      stopId: DateTime.now().millisecondsSinceEpoch.toString(),
      name: city.city,
      latitude: city.latLng.latitude,
      longitude: city.latLng.longitude,
      order: stops.length + 1,
    ));

    setState(() {});
  }

  void _removeStop(int index) {
    setState(() {
      stops.removeAt(index);
      // ---eorderring---
      for (int i = 0; i < stops.length; i++) {
        stops[i].order = i + 1;
      }
    });
  }

  void _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDateTime),
      );

      if (time != null) {
        setState(() {
          selectedDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Route Setup'),
        centerTitle: true,
        scrolledUnderElevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'From Location',
                  border: OutlineInputBorder(),
                ),
                controller: _fromLocationCtr,
                readOnly: true,
                onTap: () async {
                  final city = await Constant().searchCityLocation(context,types: ['(cities)']);
                  if (city == null) return;
                  _fromLocationCtr.text = city.city;
                  fromLocation = city;
                  setState(() {});
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter from location';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),

              TextFormField(
                controller: _toLocationCtr,
                decoration: const InputDecoration(
                  labelText: 'To Location',
                  border: OutlineInputBorder(),
                ),
                readOnly: true,
                onTap: () async {
                  final city = await Constant().searchCityLocation(context, types: ['(cities)']);
                  if (city == null) return;
                  _toLocationCtr.text = city.city;
                  toLocation = city;
                  setState(() {});
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter to location';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),

              // Date Time Picker
              ListTile(
                title: const Text('Departure Time'),
                subtitle: Text(
                  DateFormat("dd-MM-yyyy hh:mm a").format(selectedDateTime),
                ),
                trailing: const Icon(Icons.access_time),
                onTap: _selectDateTime,
                tileColor: Colors.grey[100],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Intermediate Stops',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  ElevatedButton.icon(
                    onPressed: _addStop,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Stop'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Expanded(
                child: stops.isEmpty
                    ? const Center(
                        child: Text(
                          'No intermediate stops added.\nTap "Add Stop" to add stops.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: stops.length,
                        itemBuilder: (context, index) {
                          final stop = stops[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text('${index + 1}'),
                              ),
                              title: Text(stop.name),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _removeStop(index),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 4),

              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    FocusManager.instance.primaryFocus?.unfocus();
                    _formKey.currentState!.save();

                    // Create complete route stops list

                    if (fromLocation == null || toLocation == null) {
                      return;
                    }

                    List<RouteStop> allStops = [
                      RouteStop(
                        id: 'start',
                        stopId: 'start',
                        name: fromLocation?.city ?? "",
                        latitude: fromLocation?.latLng.latitude ?? 0.0,
                        longitude: fromLocation?.latLng.longitude ?? 0.0,
                        order: 0,
                      ),
                      ...stops,
                      RouteStop(
                        id: 'end',
                        stopId: 'end',
                        name: toLocation?.city ?? "",
                        latitude: toLocation?.latLng.latitude ?? 0.0,
                        longitude: toLocation?.latLng.longitude ?? 0.0,
                        order: stops.length + 1,
                      ),
                    ];


                    // Navigate to StopPointsScreen instead of PricingSetupScreen
                    context.push(StopPointsScreen(
                      seats: widget.seats,
                      stops: allStops,
                      departureTime: selectedDateTime,
                      vehicleName: widget.vehicleName,
                      vehicleNumber: widget.vehicleNumber,
                      selectedLayout: widget.selectedLayout,
                    ));

                    // context.push(PricingSetupScreen(
                    //   seats: widget.seats,
                    //   stops: allStops,
                    //   departureTime: selectedDateTime,
                    //   vehicleName: widget.vehicleName,
                    //   vehicleNumber: widget.vehicleNumber,
                    //   selectedLayout: widget.selectedLayout,
                    // ));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Next: Setup Stop Points',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
