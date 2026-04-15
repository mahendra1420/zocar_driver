class Seat {
  String label;
  int row;
  int position;
  bool isDriver;
  bool isBooked;
  String? bookedBy;
  num? driverVehicleLayoutNameId;
  num advancePayment;
  num? id;
  List<User> users; // added users list

  Seat({
    required this.label,
    required this.row,
    this.position = 0,
    this.isDriver = false,
    this.isBooked = false,
    this.bookedBy,
    this.id,
    this.advancePayment = 0,
    this.driverVehicleLayoutNameId,
    this.users = const [],
  });

  factory Seat.driver() => Seat(label: "D", row: 0, isDriver: true);

  factory Seat.fromJson(Map<String, dynamic> json) => Seat(
        label: json['label']?.toString() ?? "",
        row: json['row'] ?? 0,
        position: json['position'] ?? 0,
        isDriver: (json['is_driver'] ?? 0) == 1,
        isBooked: (json['is_booked'] ?? 0) == 1,
        bookedBy: json['booked_by']?.toString(),
        id: num.tryParse(json['id'].toString()),
        advancePayment: num.tryParse(json['advance_payment']?.toString() ?? "0") ?? 0,
        driverVehicleLayoutNameId: json['driver_vehicle_layout_name_id'] ?? json['driver_vehicle_layout_id'],
        users: json['users'] != null ? List<User>.from(json['users'].map((u) => User.fromJson(u))) : [],
      );

  Seat copyWith({
    String? label,
    int? row,
    int? position,
    bool? isDriver,
    bool? isBooked,
    String? bookedBy,
    List<User>? users,
  }) {
    return Seat(
      label: label ?? this.label,
      row: row ?? this.row,
      position: position ?? this.position,
      isDriver: isDriver ?? this.isDriver,
      isBooked: isBooked ?? this.isBooked,
      bookedBy: bookedBy ?? this.bookedBy,
      users: users ?? this.users,
    );
  }

  Map<String, dynamic> toJson() => {
        'driver_vehicle_layout_id': id ?? driverVehicleLayoutNameId,
        'label': label,
        'row': row,
        'position': position,
        'is_driver': isDriver,
        'is_booked': isBooked,
        'booked_by': bookedBy,
        'users': users.map((u) => u.toJson()).toList(),
      };

  static List<Seat> get defaultSeatsLayout => [
        Seat(label: "D", row: 0, position: 1, isDriver: true),
        Seat(label: "P1", row: 0, position: 0),
        Seat(label: "R1S1", row: 1, position: 0),
        Seat(label: "R1S2", row: 1, position: 1),
        Seat(label: "R1S3", row: 1, position: 2),
      ];
}

class User {
  String userName;
  String userPhone;
  int fromStopId;
  String fromStopName;
  String pickupName;
  int toStopId;
  String toStopName;
  String dropName;
  String price;
  String bookedBy;

  User({
    required this.userName,
    required this.userPhone,
    required this.fromStopId,
    required this.fromStopName,
    required this.pickupName,
    required this.toStopId,
    required this.toStopName,
    required this.dropName,
    required this.price,
    required this.bookedBy,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        userName: json['user_name'] ?? "",
        userPhone: json['user_phone'] ?? "",
        fromStopId: json['from_stop_id'] ?? 0,
        fromStopName: json['from_stop_name'] ?? "",
    pickupName: json['pickup_name'] ?? "",
        toStopId: json['to_stop_id'] ?? 0,
        toStopName: json['to_stop_name'] ?? "",
    dropName: json['drop_name'] ?? "",
        price: json['price'] ?? "0",
        bookedBy: json['booked_by'] ?? "",
      );

  Map<String, dynamic> toJson() => {
        'user_name': userName,
        'user_phone': userPhone,
        'from_stop_id': fromStopId,
        'from_stop_name': fromStopName,
        'pickup_name': pickupName,
        'to_stop_id': toStopId,
        'to_stop_name': toStopName,
        'drop_name': dropName,
        'price': price,
        'booked_by': bookedBy,
      };
}
