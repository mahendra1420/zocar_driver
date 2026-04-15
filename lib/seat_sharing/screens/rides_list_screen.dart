import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/helpers/loader.dart';
import 'package:zocar_driver/helpers/navigation.dart';
import 'package:zocar_driver/helpers/size_ext.dart';
import 'package:zocar_driver/helpers/widget_binding.dart';
import 'package:zocar_driver/seat_sharing/controllers/seat_sharing_controller.dart';
import 'package:zocar_driver/seat_sharing/screens/ride_details_screen.dart';
import 'package:zocar_driver/seat_sharing/screens/seat_layout_screen.dart';

import '../models/seat_sharing_rides.dart';
import '../utils/format_date_time.dart';

class RideListScreen extends StatefulWidget {
  const RideListScreen({
    super.key,
  });

  @override
  State<RideListScreen> createState() => _RideListScreenState();
}

class _RideListScreenState extends State<RideListScreen> with TickerProviderStateMixin {
  final ctr = Get.put(SeatSharingController());
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  String _selectedFilter = 'All';
  String _searchQuery = '';
  bool _showClearSearch = false;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _filterOptions = ['All', 'Not Started', 'Completed', 'Cancelled'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
    widgetBinding((_) async {
      await getAllRides();
    });
  }

  getAllRides() async {
    final isShowLoader = ctr.seatSharingRidesResponse == null;
    if (isShowLoader) showLoader(context);
    await ctr.getAllRides();
    if (isShowLoader) hideLoader();
    setState(() {});
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<SeatSharingRideData> get _filteredRides {
    List<SeatSharingRideData> rides = ctr.ridesList;

    /// status filter
    if (_selectedFilter != 'All') {
      rides = rides.where((ride) => ride.rideStatusName == _selectedFilter).toList();
    }

    /// search filter
    if (_searchQuery.isNotEmpty) {
      rides = rides.where((ride) {
        return ride.from.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            ride.to.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            ride.stops.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    /// sorting by departure time ,newest first
    rides.sort((a, b) {
      final timeA = DateTime.tryParse(a.departureTime) ?? DateTime.now();
      final timeB = DateTime.tryParse(b.departureTime) ?? DateTime.now();
      return timeB.compareTo(timeA);
    });

    return rides;
  }

  List<String> _parseStops(String stopsString) {
    return stopsString.split(',').map((s) => s.trim()).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredRides = _filteredRides;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.grey[50],
        foregroundColor: Colors.black,
        title: const Text(
          'My Seat Sharing Rides',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search rides by location...',
                      prefixIcon: Icon(Icons.search),
                      suffixIcon: _showClearSearch
                          ? IconButton(
                              onPressed: () {
                                _showClearSearch = false;
                                _searchController.clear();
                                _searchQuery = '';
                                setState(() {});
                              },
                              icon: Icon(Icons.close))
                          : null,
                      hintStyle: TextStyle(fontWeight: FontWeight.w400, color: Colors.grey),
                      border: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade100, width: 0.5)),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade100, width: 0.5)),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.indigo.shade200, width: 0.8)),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onTapOutside: (event) {
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        _showClearSearch = value.trim().isNotEmpty;
                      });
                    },
                  ),
                ),
              ),

              /// filter options chipssss
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filterOptions.length,
                  itemBuilder: (context, index) {
                    final filter = _filterOptions[index];
                    final isSelected = _selectedFilter == filter;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(filter),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        },
                        backgroundColor: Colors.white,
                        selectedColor: Colors.blue[100],
                        checkmarkColor: Colors.blue,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.blue : Colors.grey[700],
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: filteredRides.isEmpty
            ? _buildEmptyState()
            : RefreshIndicator(
                onRefresh: () async {
                  await ctr.getAllRides();
                },
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(4.w, 1.h, 4.w, 8.h),
                  itemCount: filteredRides.length,
                  itemBuilder: (context, index) {
                    return _buildRideCard(filteredRides[index], index);
                  },
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push(SeatLayoutScreen());
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New Ride'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.directions_car_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty || _selectedFilter != 'All' ? 'No rides found' : 'No rides available',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty || _selectedFilter != 'All' ? 'Try adjusting your search or filters' : 'Create your first ride to get started',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (_searchQuery.isNotEmpty || _selectedFilter != 'All')
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _searchQuery = '';
                  _selectedFilter = 'All';
                  _searchController.clear();
                  _showClearSearch = false;
                });
              },
              child: const Text('Clear Filters'),
            ),
        ],
      ),
    );
  }

  Widget _buildRideCard(SeatSharingRideData ride, int index) {
    final stops = _parseStops(ride.stops);

    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + (index * 100)),
      curve: Curves.easeOutBack,
      margin: EdgeInsets.only(bottom: 1.h),
      child: Card(
        elevation: 2,
        color: Colors.white,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            _showRideDetails(ride);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (ride.rideStatusEnum.color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            (ride.rideStatusEnum.icon),
                            size: 16,
                            color: (ride.rideStatusEnum.color),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            ride.rideStatusEnum.displayName,
                            style: TextStyle(
                              color: (ride.rideStatusEnum.color),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'ID: ${ride.id}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                ///
                ///
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ///
                          ///
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  ride.from,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          ///
                          ///
                          if (stops.length > 2) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 2,
                                    height: 20,
                                    color: Colors.grey[300],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${stops.length - 2} stops',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 4),

                          ///
                          ///
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  ride.to,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    ///
                    ///
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: ride.rideStatusEnum.color[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                           Icon(
                            Icons.schedule,
                            color: ride.rideStatusEnum.color,
                            size: 20,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatDateTime(ride.departureTime),
                            style:  TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: ride.rideStatusEnum.color,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                ///
                ///
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: stops.map((stop) {
                            final isLast = stop == stops.last;
                            return Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    stop,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                if (!isLast) const SizedBox(width: 4),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    // Action buttons
                    // Row(
                    //   children: [
                    //     IconButton(
                    //       onPressed: () => _shareRide(ride),
                    //       icon: const Icon(Icons.share, size: 20),
                    //       tooltip: 'Share',
                    //     ),
                    //     IconButton(
                    //       onPressed: () => _showRideDetails(ride),
                    //       icon: const Icon(Icons.info_outline, size: 20),
                    //       tooltip: 'Details',
                    //     ),
                    //   ],
                    // ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRideDetails(SeatSharingRideData ride) async {
    showLoader(context);
    final res = await ctr.repo.rideDetails(ride.id.toString());
    hideLoader();
    if (res.status) {
      context.push(RideDetailsScreen(ride: res.data));
    } else {
      ShowToastDialog.showToast(res.message);
    }
    return;
  }
}

///
///
// showModalBottomSheet(
//   context: context,
//   backgroundColor: Colors.transparent,
//   isScrollControlled: true,
//   builder: (context) => DraggableScrollableSheet(
//     initialChildSize: 0.7,
//     minChildSize: 0.5,
//     maxChildSize: 0.9,
//     builder: (context, scrollController) {
//       return Container(
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//         ),
//         child: Column(
//           children: [
//             // Handle bar
//             Container(
//               margin: const EdgeInsets.only(top: 12),
//               width: 40,
//               height: 4,
//               decoration: BoxDecoration(
//                 color: Colors.grey[300],
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//
//             Expanded(
//               child: SingleChildScrollView(
//                 controller: scrollController,
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Header
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 6,
//                           ),
//                           decoration: BoxDecoration(
//                             color: _getStatusColor(ride.rideStatusName).withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(
//                                 _getStatusIcon(ride.rideStatusName),
//                                 size: 16,
//                                 color: _getStatusColor(ride.rideStatusName),
//                               ),
//                               const SizedBox(width: 4),
//                               Text(
//                                 ride.rideStatusName,
//                                 style: TextStyle(
//                                   color: _getStatusColor(ride.rideStatusName),
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const Spacer(),
//                         Text(
//                           'Ride #${ride.id}',
//                           style: const TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 24),
//
//                     // Route details
//                     const Text(
//                       'Route Details',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//
//                     ..._parseStops(ride.stops).asMap().entries.map((entry) {
//                       final index = entry.key;
//                       final stop = entry.value;
//                       final isFirst = index == 0;
//                       final isLast = index == _parseStops(ride.stops).length - 1;
//
//                       return Row(
//                         children: [
//                           Column(
//                             children: [
//                               Container(
//                                 width: 16,
//                                 height: 16,
//                                 decoration: BoxDecoration(
//                                   color: isFirst ? Colors.green : (isLast ? Colors.red : Colors.blue),
//                                   shape: BoxShape.circle,
//                                 ),
//                               ),
//                               if (!isLast)
//                                 Container(
//                                   width: 2,
//                                   height: 30,
//                                   color: Colors.grey[300],
//                                 ),
//                             ],
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(vertical: 8),
//                               child: Text(
//                                 stop,
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: isFirst || isLast ? FontWeight.bold : FontWeight.normal,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     }).toList(),
//
//                     const SizedBox(height: 24),
//
//                     // Time details
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.blue[50],
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Row(
//                         children: [
//                           const Icon(Icons.schedule, color: Colors.blue),
//                           const SizedBox(width: 12),
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 'Departure Time',
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.blue,
//                                 ),
//                               ),
//                               Text(
//                                 _formatDateTime(ride.departureTime),
//                                 style: const TextStyle(fontSize: 16),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     const SizedBox(height: 16),
//
//                     // Additional info
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[50],
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text(
//                             'Additional Information',
//                             style: TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 16,
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           _buildInfoRow('Driver ID', ride.driverId.toString()),
//                           _buildInfoRow('Created', DateFormat('MMM dd, yyyy').format(DateTime.parse(ride.createdAt))),
//                           _buildInfoRow('Last Updated', DateFormat('MMM dd, yyyy').format(DateTime.parse(ride.updatedAt))),
//                         ],
//                       ),
//                     ),
//
//                     const SizedBox(height: 24),
//
//                     // Action buttons
//                     Row(
//                       children: [
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             onPressed: () => _shareRide(ride),
//                             icon: const Icon(Icons.share),
//                             label: const Text('Share Ride'),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.blue,
//                               foregroundColor: Colors.white,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: OutlinedButton.icon(
//                             onPressed: () {
//                               Navigator.pop(context);
//                               // Navigate to edit ride
//                             },
//                             icon: const Icon(Icons.edit),
//                             label: const Text('Edit Ride'),
//                             style: OutlinedButton.styleFrom(
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       );
//     },
//   ),
// );
///
///
