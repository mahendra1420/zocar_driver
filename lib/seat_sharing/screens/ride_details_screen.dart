import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:zocar_driver/constant/show_toast_dialog.dart';
import 'package:zocar_driver/helpers/loader.dart';
import 'package:zocar_driver/helpers/navigation.dart';
import 'package:zocar_driver/seat_sharing/models/stop_point.dart';
import 'package:zocar_driver/seat_sharing/repo/seat_sharing_repo.dart';
import 'package:zocar_driver/seat_sharing/utils/ride_status_enum.dart';
import 'package:zocar_driver/seat_sharing/widgets/seat_details_bottomsheet.dart';

import '../controllers/seat_sharing_controller.dart';
import '../models/ride_details.dart';
import '../utils/format_date_time.dart';
import '../utils/group_seats_by_row.dart';
import '../widgets/seat_row.dart';
import 'seat_layout_screen.dart';

///
///
/// NOTE: this is seat sharing ride details screen (not normal ride details)
///
///
class RideDetailsScreen extends StatefulWidget {
  final RideDetailsData ride;

  const RideDetailsScreen({super.key, required this.ride});

  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> with TickerProviderStateMixin {
  final repo = SeatSharingRepo();
  final ctr = Get.find<SeatSharingController>();
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final ScrollController _scrollController = ScrollController();
  bool _isAppBarCollapsed = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    final isCollapsed = _scrollController.hasClients && _scrollController.offset > (200 - kToolbarHeight); // tweak threshold
    if (isCollapsed != _isAppBarCollapsed) {
      setState(() {
        _isAppBarCollapsed = isCollapsed;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  String _getStopName(String stopId) {
    final stop = widget.ride.stops.where((s) => s.stopId == stopId).firstOrNull;
    return stop?.name ?? stopId;
  }

  int _getAvailableSeats() {
    return widget.ride.seats.where((seat) => !seat.isBooked && !seat.isDriver).length;
  }

  int _getBookedSeats() {
    return widget.ride.seats.where((seat) => seat.isBooked).length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: ScrollbarTheme(
        data: ScrollbarThemeData(thumbColor: WidgetStatePropertyAll(widget.ride.rideStatusEnum.color), crossAxisMargin: 1, radius: Radius.circular(8)),
        child: Scrollbar(
          thumbVisibility: true,
          controller: _scrollController,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Custom App Bar with gradient
              SliverAppBar(
                expandedHeight: 200,
                floating: false,
                pinned: true,
                actions: [
                  if (_isAppBarCollapsed)
                    IconButton(
                        onPressed: () {
                          _scrollController.animateTo(0, duration: 500.milliseconds, curve: Curves.easeInSine);
                        },
                        icon: Icon(Icons.keyboard_arrow_down_outlined)),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          (widget.ride.rideStatusEnum.color),
                          (widget.ride.rideStatusEnum.color).withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Ride #${widget.ride.id}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white, width: 1),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        (widget.ride.rideStatusEnum.icon),
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        widget.ride.rideStatusEnum.displayName,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.schedule, color: Colors.white, size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  formatDateTime(widget.ride.departureTime),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.route, color: Colors.white, size: 18),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${widget.ride.from} → ${widget.ride.to}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              ///
              ///
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'Available',
                            _getAvailableSeats().toString(),
                            Icons.event_seat,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            'Booked',
                            _getBookedSeats().toString(),
                            Icons.person,
                            Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            'Total Stops',
                            widget.ride.stops.length.toString(),
                            Icons.location_on,
                            Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Builder(builder: (context) {
                  final advancePaidSeats = widget.ride.seats.where((element) => element.advancePayment > 0);
                  final advancePaidAmount = advancePaidSeats.fold(0.0, (prev, e) => prev + e.advancePayment);
                  if (advancePaidAmount <= 0) return SizedBox();
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.blue.shade50,
                              Colors.white,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 2,
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            // crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.currency_rupee,
                                color: Colors.green.shade700,
                                size: 15,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade800,
                                      height: 1.0,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: advancePaidAmount.toStringAsFixed(0),
                                        style: TextStyle(
                                          color: Colors.green.shade700,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const TextSpan(
                                        text: ' received advance for seat(s): ',
                                      ),
                                      TextSpan(
                                        text: advancePaidSeats.map((e) => e.label).join(", "),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const TextSpan(text: '.'),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),

              ///
              ///
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: Colors.blue,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: Colors.blue,
                    indicatorWeight: 3,
                    dividerHeight: 0,
                    indicatorSize: TabBarIndicatorSize.tab,
                    tabs: const [
                      Tab(text: 'Seats', icon: Icon(Icons.event_seat, size: 20)),
                      Tab(text: 'Route', icon: Icon(Icons.route, size: 20)),
                      Tab(text: 'Pricing', icon: Icon(Icons.currency_rupee, size: 20)),
                      Tab(text: 'Details', icon: Icon(Icons.info_outline, size: 20)),
                    ],
                  ),
                ),
              ),

              ///
              ///
              SliverFillRemaining(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildSeatsTab(),
                      _buildRouteTab(),
                      _buildPricingTab(),
                      _buildDetailsTab(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      ///
      ///
      floatingActionButtonLocation: FloatingActionButtonLocation.miniEndFloat,
      floatingActionButton: (RideStatus.upcoming == widget.ride.rideStatusEnum && widget.ride.departureDateTime.difference(DateTime.now()).inMinutes > 5)
          ? FloatingActionButton(
              heroTag: "edit",
              onPressed: () {
                context.push(SeatLayoutScreen(rideDetailsData: widget.ride));
              },
              backgroundColor: Colors.teal,
              child: const Icon(Icons.edit, color: Colors.white),
            )
          : null,

      ///
      ///
      bottomNavigationBar: switch (widget.ride.rideStatusEnum) {
        RideStatus.cancelled => null,
        RideStatus.completed => null,
        RideStatus.upcoming => buildNotStartedUpcoming(context),
        RideStatus.notStarted => buildNotStartedUpcoming(context),
        RideStatus.started => SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, -2),
                    blurRadius: 6,
                  )
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: buildElevatedButton(
                      context,
                      label: "Complete Ride",
                      icon: Icons.check_circle_outline,
                      color: Colors.green,
                      onTap: () async {
                        showLoader(context);
                        final res = await repo.completeSeatSharingRide(widget.ride.id.toString());
                        hideLoader();
                        if (res.$1) {
                          ctr.getAllRides();
                          setState(() => widget.ride.rideStatus = RideStatus.completed.code);
                        } else {
                          ShowToastDialog.showToast(res.$2);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
      },
    );
  }

  SafeArea buildNotStartedUpcoming(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, -2),
              blurRadius: 6,
            )
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: buildElevatedButton(
                context,
                icon: Icons.cancel_outlined,
                foregroundColor: Colors.red,
                color: Colors.red.withOpacity(0.1),
                label: "Cancel Ride",
                elevation: 0,
                onTap: () async {
                  showLoader(context);
                  final res = await repo.cancelSeatSharingRide(widget.ride.id.toString());
                  hideLoader();
                  if (res.$1) {
                    ctr.getAllRides();
                    setState(() => widget.ride.rideStatus = RideStatus.cancelled.code);
                  } else {
                    ShowToastDialog.showToast(res.$2);
                  }
                },
              ),
            ),
            const SizedBox(width: 16),
            StatefulBuilder(builder: (context, refresh) {
              final enabled = widget.ride.departureDateTime.difference(DateTime.now()).inMinutes.abs() < 60;
              return Expanded(
                child: buildElevatedButton(
                  context,
                  label: "Start Ride",
                  enabled: enabled,
                  icon: Icons.play_arrow_rounded,
                  color: Theme.of(context).colorScheme.primary,
                  onTap: () async {
                    if (!enabled) {
                      ShowToastDialog.showToast("You can start the ride only within 1 hour of departure time.", position: EasyLoadingToastPosition.bottom);
                      refresh(() {});
                      return;
                    }
                    showLoader(context);
                    final res = await repo.startSeatSharingRide(widget.ride.id.toString());
                    hideLoader();
                    if (res.$1) {
                      ctr.getAllRides();
                      setState(() => widget.ride.rideStatus = RideStatus.started.code);
                    } else {
                      ShowToastDialog.showToast(res.$2);
                    }
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  ElevatedButton buildElevatedButton(
    BuildContext context, {
    required IconData icon,
    required Color color,
    Color? foregroundColor,
    double? elevation,
    required String label,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled ? color : Colors.grey,
        foregroundColor: foregroundColor ?? Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        elevation: elevation ?? 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRouteTab() {
    final stops = widget.ride.stops;
    stops.sort((a, b) => (a.order).compareTo((b.order)));

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Route Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: ListView.builder(
                  itemCount: stops.length,
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final stop = stops[index];
                    final isFirst = index == 0;
                    final isLast = index == stops.length - 1;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: isFirst ? Colors.green : (isLast ? Colors.red : Colors.blue),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                            if (!isLast)
                              Container(
                                width: 3,
                                height: 40 + (stop.stopPoints.length * 30.0),
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12 ,vertical: 8),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: isFirst || isLast ? Colors.blue[50] : Colors.grey[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isFirst || isLast ? Colors.blue.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stop.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isFirst || isLast ? FontWeight.bold : FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 14,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        '${stop.latitude}, ${stop.longitude}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (isFirst || isLast)
                                  Container(
                                    margin: const EdgeInsets.only(top: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isFirst ? Colors.green : Colors.red,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      isFirst ? 'START' : 'END',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                if (stop.stopPoints.isNotEmpty)
                                  Container(
                                    margin: const EdgeInsets.only(top: 8),
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: Colors.grey.withOpacity(0.2),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.place,
                                              size: 12,
                                              color: Colors.grey[700],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Stop Points',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        ...stop.stopPoints.asMap().entries.map((entry) {
                                          final pointIndex = entry.key;
                                          final stopPoint = entry.value;

                                          return Padding(
                                            padding: EdgeInsets.only(
                                              bottom: pointIndex < stop.stopPoints.length - 1 ? 4.0 : 0.0,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 6,
                                                  height: 6,
                                                  decoration: BoxDecoration(
                                                    color: Colors.orange,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      Text(
                                                        stopPoint.name,
                                                        style: const TextStyle(
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                      if(stopPoint.type != StopPointType.both)
                                                      Text(
                                                        " (${stopPoint.type != StopPointType.both ? stopPoint.type.name.capitalizeFirst : ""} only)",
                                                        style: const TextStyle(
                                                          fontSize: 8,
                                                          color: Colors.grey,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildRouteTab() {
  //   final stops = widget.ride.stops;
  //   stops.sort((a, b) => (a.order).compareTo((b.order)));
  //
  //   return Card(
  //     elevation: 2,
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //     child: Padding(
  //       padding: const EdgeInsets.all(20),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           const Text(
  //             'Route Details',
  //             style: TextStyle(
  //               fontSize: 20,
  //               fontWeight: FontWeight.bold,
  //             ),
  //           ),
  //           const SizedBox(height: 20),
  //           Expanded(
  //             child: SingleChildScrollView(
  //               child: ListView.builder(
  //                 itemCount: stops.length,
  //                 physics: NeverScrollableScrollPhysics(),
  //                 shrinkWrap: true,
  //                 itemBuilder: (context, index) {
  //                   final stop = stops[index];
  //                   final isFirst = index == 0;
  //                   final isLast = index == stops.length - 1;
  //
  //                   return Row(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Column(
  //                         children: [
  //                           Container(
  //                             width: 20,
  //                             height: 20,
  //                             decoration: BoxDecoration(
  //                               color: isFirst ? Colors.green : (isLast ? Colors.red : Colors.blue),
  //                               shape: BoxShape.circle,
  //                               border: Border.all(color: Colors.white, width: 2),
  //                               boxShadow: [
  //                                 BoxShadow(
  //                                   color: Colors.black.withOpacity(0.2),
  //                                   blurRadius: 4,
  //                                   offset: const Offset(0, 2),
  //                                 ),
  //                               ],
  //                             ),
  //                           ),
  //                           if (!isLast)
  //                             Container(
  //                               width: 3,
  //                               height: 40,
  //                               margin: const EdgeInsets.symmetric(vertical: 4),
  //                               decoration: BoxDecoration(
  //                                 color: Colors.grey[300],
  //                                 borderRadius: BorderRadius.circular(2),
  //                               ),
  //                             ),
  //                         ],
  //                       ),
  //                       const SizedBox(width: 16),
  //                       Expanded(
  //                         child: Container(
  //                           padding: const EdgeInsets.all(12),
  //                           margin: const EdgeInsets.only(bottom: 8),
  //                           decoration: BoxDecoration(
  //                             color: isFirst || isLast ? Colors.blue[50] : Colors.grey[50],
  //                             borderRadius: BorderRadius.circular(8),
  //                             border: Border.all(
  //                               color: isFirst || isLast ? Colors.blue.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
  //                             ),
  //                           ),
  //                           child: Column(
  //                             crossAxisAlignment: CrossAxisAlignment.start,
  //                             children: [
  //                               Text(
  //                                 stop.name,
  //                                 style: TextStyle(
  //                                   fontSize: 16,
  //                                   fontWeight: isFirst || isLast ? FontWeight.bold : FontWeight.w500,
  //                                 ),
  //                               ),
  //                               const SizedBox(height: 4),
  //                               Row(
  //                                 children: [
  //                                   Icon(
  //                                     Icons.location_on,
  //                                     size: 14,
  //                                     color: Colors.grey[600],
  //                                   ),
  //                                   const SizedBox(width: 4),
  //                                   Expanded(
  //                                     child: Text(
  //                                       '${stop.latitude}, ${stop.longitude}',
  //                                       style: TextStyle(
  //                                         fontSize: 12,
  //                                         color: Colors.grey[600],
  //                                       ),
  //                                     ),
  //                                   ),
  //                                 ],
  //                               ),
  //                               if (isFirst || isLast)
  //                                 Container(
  //                                   margin: const EdgeInsets.only(top: 6),
  //                                   padding: const EdgeInsets.symmetric(
  //                                     horizontal: 8,
  //                                     vertical: 2,
  //                                   ),
  //                                   decoration: BoxDecoration(
  //                                     color: isFirst ? Colors.green : Colors.red,
  //                                     borderRadius: BorderRadius.circular(10),
  //                                   ),
  //                                   child: Text(
  //                                     isFirst ? 'START' : 'END',
  //                                     style: const TextStyle(
  //                                       color: Colors.white,
  //                                       fontSize: 10,
  //                                       fontWeight: FontWeight.bold,
  //                                     ),
  //                                   ),
  //                                 ),
  //                             ],
  //                           ),
  //                         ),
  //                       ),
  //                     ],
  //                   );
  //                 },
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSeatsTab() {
    final seats = widget.ride.seats;

    final rows = groupSeatsByRow(seats);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Seat Layout',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLegendItem(Colors.blue, "Driver"),
                _buildLegendItem(Colors.green, "Available"),
                _buildLegendItem(Colors.red, "Booked"),
              ],
            ),
            const SizedBox(height: 20),

            /// --- seat layout --
            ///
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: rows.asMap().entries.map((entry) {
                      final rowIndex = entry.key;
                      final rowSeats = entry.value;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: SeatRow(
                          rowSeats: rowSeats,
                          rowIndex: rowIndex,
                          onTap: (seat) {
                            SeatDetailsBottomSheet.show(context, seat, widget.ride.rideStatusEnum.isUpcomingOrNotStarted);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),

            ///
            ///
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        seats.length.toString(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const Text('Total Seats'),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        _getAvailableSeats().toString(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Text('Available'),
                    ],
                  ),
                  Column(
                    children: [
                      Text(
                        _getBookedSeats().toString(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const Text('Booked'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }

  Widget _buildPricingTab() {
    final pricing = widget.ride.pricing;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Route Pricing',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: ListView.builder(
                  itemCount: pricing.length,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final price = pricing[index];
                    final fromStop = _getStopName(price.fromStopId);
                    final toStop = _getStopName(price.toStopId);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue[50]!, Colors.white],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        fromStop,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        toStop,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              '₹${price.price}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: const Text(
                      'Total Potential Earnings:',
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '₹${pricing.fold(0.0, (sum, p) => sum + (p.price))}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsTab() {
    final ride = widget.ride;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Additional Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    _buildInfoRow('Driver ID', ride.driverId.toString()),
                    _buildInfoRow('Vehicle Name', ride.vehicleName.toString()),
                    _buildInfoRow('Vehicle Number', ride.vehicleNumber.toString()),
                    Divider(),
                    _buildInfoRow('Created', DateFormat('MMM dd, yyyy').format(DateTime.parse(ride.createdAt))),
                    _buildInfoRow('Last Updated', DateFormat('MMM dd, yyyy').format(DateTime.parse(ride.updatedAt))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
