import 'dart:convert';

import 'package:zocar_driver/model/tax_model.dart';

class RideModel {
  String? success;
  String? error;
  String? message;
  List<RideData>? data;
  Pagination? pagination;

  RideModel({this.success, this.error, this.message, this.data, this.pagination});

  RideModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    error = json['error'];
    message = json['message'];
    if (json['data'] != null) {
      data = <RideData>[];
      json['data'].forEach((v) {
        data!.add(RideData.fromJson(v));
      });
    }
    pagination = json['pagination'] != null ? Pagination.fromJson(json['pagination']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Pagination {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  Pagination({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['current_page'] ?? 1,
      perPage: json['per_page'] ?? 10,
      total: json['total'] ?? 0,
      lastPage: json['last_page'] ?? 1,
    );
  }
}

class RideData {
  String? id;
  String? star;
  String? comment;
  String? commentDriver;
  String? idUserApp;
  String? distanceUnit;
  String? departName;
  String? destinationName;
  String? latitudeDepart;
  String? longitudeDepart;
  String? latitudeArrivee;
  String? longitudeArrivee;
  String? place;
  String? statut;
  String? idConducteur;
  String? creer;
  String? trajet;
  String? feelSafeDriver;
  String? nom;
  String? prenom;
  List<Stops>? stops;
  String? distance;
  String? phone;
  String? photoPath;
  String? nomConducteur;
  String? prenomConducteur;
  String? driverPhone;
  String? dateRetour;
  String? heureRetour;
  String? statutRound;
  String? montant;
  String? duree;
  String? userId;
  String? paymentStatus;
  String? payment;
  String? paymentImage;
  String? tripObjective;
  String? ageChildren1;
  String? ageChildren2;
  String? ageChildren3;
  String? moyenne;
  String? moyenneDriver;
  String? idVehicle;
  String? brand;
  String? model;
  String? carMake;
  String? milage;
  String? km;
  String? color;
  String? numberplate;
  String? passenger;
  String? discount;
  String? tipAmount;
  String? otp;
  String? rideType;
  String? type;
  String? return_date;
  String? return_hour;
  String? existingUserId;
  String? adminCommission;
  UserInfo? userInfo;
  PackageDetails? packageDetails;
  List<TaxModel>? taxModel;
  dynamic advancePayment;
  dynamic totalAmount;
  String? vehicle_type;
  String? vehicle_id;
  String? extraKmCharge;
  String? extraMinCharge;
  String? tollParkingCharge;

  // String? noteId;
  String? receivedComment;
  String? receivedRating;
  String? givenRating;
  String? givenComment;
  bool missedRide = false;
  int? advancePaymentStatus;
  String? farePrice;
  String? taxAmount;
  double? remainingPayment;
  String? extraAdvanceAmountTakenByDriver;




  String get vehicleTypeName =>
      vehicle_type ??
      (vehicle_id == "1"
          ? "sedan"
          : vehicle_id == "6"
              ? "Suv"
              : "-");

  bool get isCompleted => statut?.toLowerCase() == "completed";

  bool get isShowContact => (statut == "on ride" || statut == "confirmed");

  bool get isRejected => statut?.toLowerCase() == "rejected";

  bool get isCompletedOrRejected => isCompleted || isRejected;

  bool get isReviewAdded => num.tryParse(givenRating.toString()) != 0;

  bool get isPaymentDone => paymentStatus == "yes";

  bool get isNew => statut?.toLowerCase() == "new";
  bool get isConfirmedOrOnRide => (statut == "on ride" || statut == "confirmed");
  bool get isCompletedButPaymentAndReviewPending => isCompleted && (!isReviewAdded || !isPaymentDone);

  bool get isCompletedAndAllDone => isCompleted && isReviewAdded && isPaymentDone;

  bool get isActiveRide => (statut == "confirmed" || statut == "on ride") || (statut == "accepted" || statut == "onride" || statut == "arrived");

  RideData(
      {this.id,
      // this.noteId,
      this.star,
      this.comment,
      this.commentDriver,
      this.idUserApp,
      this.distanceUnit,
      this.departName,
      this.destinationName,
      this.latitudeDepart,
      this.longitudeDepart,
      this.latitudeArrivee,
      this.longitudeArrivee,
      // this.numberPoeple,
      this.place,
      this.statut,
      this.idConducteur,
      this.creer,
      this.type,
      this.trajet,
      this.feelSafeDriver,
      this.nom,
      this.prenom,
      this.distance,
      this.phone,
      this.photoPath,
      this.nomConducteur,
      this.prenomConducteur,
      this.driverPhone,
      this.dateRetour,
      this.heureRetour,
      this.statutRound,
      this.montant,
      this.duree,
      this.userId,
      this.paymentStatus,
      this.payment,
      this.paymentImage,
      this.tripObjective,
      this.ageChildren1,
      this.ageChildren2,
      this.ageChildren3,
      this.moyenne,
      this.moyenneDriver,
      this.idVehicle,
      this.brand,
      this.return_hour,
      this.model,
      this.carMake,
      this.milage,
      this.km,
      this.return_date,
      this.color,
      this.numberplate,
      this.passenger,
      this.discount,
      this.tipAmount,
      this.stops,
      this.vehicle_id,
      this.vehicle_type,
      this.otp,
      this.taxModel,
      this.rideType,
      this.userInfo,
      this.missedRide = false,
      this.existingUserId,
      this.packageDetails,
      this.adminCommission,
      this.advancePayment,
      this.receivedComment,
      this.receivedRating,
      this.givenRating,
      this.givenComment,
      this.totalAmount,
        this.extraKmCharge,
        this.extraMinCharge,
        this.advancePaymentStatus,
        this.farePrice,
        this.tollParkingCharge,
        this.taxAmount,
        this.remainingPayment,
        this.extraAdvanceAmountTakenByDriver,


      });

  RideData.fromJson(Map<String, dynamic> json) {
    // List<TaxModel>? taxList = [];
    // if (json['tax'] != null) {
    //   taxList = <TaxModel>[];
    //   json['tax'].forEach((v) {
    //     taxList!.add(TaxModel.fromJson(v));
    //   });
    // }

    List<TaxModel>? taxList = [];
    final rawTax = json['tax'];
    if (rawTax != null) {
      List<dynamic>? taxJsonList;

      if (rawTax is List) {
        // Already a parsed list
        taxJsonList = rawTax;
      } else if (rawTax is String && rawTax.trim().isNotEmpty) {
        // Comes as a JSON string — decode it first
        try {
          final decoded = jsonDecode(rawTax);
          if (decoded is List) {
            taxJsonList = decoded;
          }
        } catch (_) {}
      }

      if (taxJsonList != null) {
        for (var v in taxJsonList) {
          taxList.add(TaxModel.fromJson(v));
        }
      }
    }
    id = json['id'].toString();
    // noteId = json['note_id'].toString();
    star = json['niveau']?.toString();
    missedRide = (json['missed_ride']?.toString() == "1" || json['missed_ride']?.toString() == "true") && (json['statut'].toString() != "new");
    comment = json['comment']?.toString();
    commentDriver = json['comment_driver']?.toString();
    vehicle_type = json['vehicle_type'].toString();
    vehicle_id = json['vehicle_id'].toString();
    receivedComment = json['received_comment']?.toString() ?? '';
    receivedRating = json['received_rating']?.toString() ?? "0";
    givenRating = json['given_rating']?.toString() ?? "0";
    givenComment = json['given_comment']?.toString() ?? '';
    idUserApp = json['id_user_app'].toString();
    distanceUnit = json['distance_unit'].toString();
    departName = json['depart_name'].toString();
    destinationName = json['destination_name'].toString();
    latitudeDepart = json['latitude_depart'].toString();
    longitudeDepart = json['longitude_depart'].toString();
    latitudeArrivee = json['latitude_arrivee'].toString();
    longitudeArrivee = json['longitude_arrivee'].toString();
    // numberPoeple = json['number_poeple'].toString();
    place = json['place'].toString();
    statut = json['statut'].toString() == "new"
        ? json['statut'].toString()
        : (json['missed_ride']?.toString() == "1" || json['missed_ride']?.toString() == "true")
            ? "missed"
            : json['statut'].toString();
    stops = json['stops'] != null && json['stops'] is List ? (json['stops'] as List).map((v) => Stops.fromJson(v)).toList() : [];
    if (json['user_info'] != null) {
      userInfo = UserInfo.fromJson(json['user_info']);
    }
    idConducteur = json['id_conducteur'].toString();
    creer = json['creer'].toString();
    trajet = json['trajet'].toString();
    feelSafeDriver = json['feel_safe_driver'].toString();
    nom = json['nom'].toString();
    prenom = json['prenom'].toString();
    advancePayment = json['advance_payment'];
    distance = json['distance'].toString();
    phone = json['phone'].toString();
    photoPath = json['photo_path'].toString();
    nomConducteur = json['nomConducteur'].toString();
    prenomConducteur = json['prenomConducteur'].toString();
    driverPhone = json['driverPhone'].toString();
    dateRetour = json['date_retour'].toString();
    heureRetour = json['heure_retour'].toString();
    statutRound = json['statut_round'].toString();
    montant = json['montant'].toString();
    duree = json['duree'].toString();
    userId = json['userId'].toString();
    paymentStatus = json['statut_paiement'].toString();
    payment = json['payment'].toString();
    paymentImage = json['payment_image'].toString();
    tripObjective = json['trip_objective'].toString();
    ageChildren1 = json['age_children1'].toString();
    ageChildren2 = json['age_children2'].toString();
    ageChildren3 = json['age_children3'].toString();
    driverPhone = json['driver_phone'].toString();
    moyenne = json['moyenne'].toString();
    moyenneDriver = json['moyenne_driver'].toString();
    idVehicle = json['idVehicule'].toString();
    brand = json['brand'].toString();
    model = json['model'].toString();
    carMake = json['car_make'].toString();
    milage = json['milage'].toString();
    km = json['km'].toString();
    color = json['color'].toString();
    numberplate = json['numberplate'].toString();
    passenger = json['passenger'].toString();
    discount = json['discount'].toString();
    tipAmount = json['tip_amount'].toString();
    totalAmount = json['total_amount'].toString();
    otp = json['otp'].toString();
    rideType = json['ride_type'].toString();
    type = json['type']?.toString();
    return_date = json['return_date']?.toString();
    return_hour = json['return_hour']?.toString();
    existingUserId = json['existing_user_id'].toString();
    adminCommission = json['admin_commission'].toString();
    extraKmCharge = json['extra_km_charge'];
    extraMinCharge = json['extra_min_charge'];
    tollParkingCharge = json['toll_parking_charge'];
    advancePaymentStatus = json['advance_payment_status'];
    farePrice = json['fare_price'];
    taxAmount = json['tax_amount'];
    remainingPayment = (json['remaining_payment'] != null)
        ? double.tryParse(json['remaining_payment'].toString())
        : null;
    extraAdvanceAmountTakenByDriver =
    json['extra_advance_amount_taken_by_driver'];
    packageDetails = json['package_details'] != null
    ? PackageDetails.fromJson(json['package_details'])
        : null;
    taxModel = taxList;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['id_user_app'] = idUserApp;
    data['distance_unit'] = distanceUnit;
    data['depart_name'] = departName;
    data['destination_name'] = destinationName;
    data['latitude_depart'] = latitudeDepart;
    data['longitude_depart'] = longitudeDepart;
    data['latitude_arrivee'] = latitudeArrivee;
    data['longitude_arrivee'] = longitudeArrivee;
    data['missed_ride'] = missedRide ? "1" : "0";
    data['niveau'] = star;
    data['comment'] = comment;
    data['comment_driver'] = commentDriver;
    // data['number_poeple'] = numberPoeple;
    data['place'] = place;
    data['statut'] = statut;
    data['id_conducteur'] = idConducteur;
    data['creer'] = creer;
    data['trajet'] = trajet;
    data['feel_safe_driver'] = feelSafeDriver;
    data['nom'] = nom;
    data['prenom'] = prenom;
    data['distance'] = distance;
    data['phone'] = phone;
    data['photo_path'] = photoPath;
    data['nomConducteur'] = nomConducteur;
    data['prenomConducteur'] = prenomConducteur;
    data['driverPhone'] = driverPhone;
    data['date_retour'] = dateRetour;
    data['heure_retour'] = heureRetour;
    data['statut_round'] = statutRound;
    data['montant'] = montant;
    data['duree'] = duree;
    data['userId'] = userId;
    data['statut_paiement'] = paymentStatus;
    data['payment'] = payment;
    data['payment_image'] = paymentImage;
    data['trip_objective'] = tripObjective;
    data['age_children1'] = ageChildren1;
    data['age_children2'] = ageChildren2;
    data['age_children3'] = ageChildren3;
    data['driver_phone'] = driverPhone;
    data['moyenne'] = moyenne;
    data['moyenne_driver'] = moyenneDriver;
    data['idVehicule'] = idVehicle;
    data['brand'] = brand;
    data['model'] = model;
    data['car_make'] = carMake;
    data['milage'] = milage;
    data['km'] = km;
    data['color'] = color;
    data['numberplate'] = numberplate;
    data['passenger'] = passenger;
    data['discount'] = discount;
    data['tip_amount'] = tipAmount;
    data['total_amount'] = totalAmount;
    data['otp'] = otp;
    data['ride_type'] = rideType;
    data['existing_user_id'] = existingUserId;
    data['advance_payment'] = this.advancePayment;
    data['advance_payment_status'] = this.advancePaymentStatus;
    data['fare_price'] = this.farePrice;

    data['admin_commission'] = adminCommission;
    if (this.packageDetails != null) {
      data['package_details'] = this.packageDetails!.toJson();
    }
    if (userInfo != null) {
      data['user_info'] = userInfo!.toJson();
    }
    if (stops!.isNotEmpty) {
      data['stops'] = stops!.map((v) => v.toJson()).toList();
    } else {
      data['stops'] = [];
    }
    data['tax'] = taxModel != null ? taxModel!.map((v) => v.toJson()).toList() : null;
    data['received_comment'] = receivedComment;
    data['received_rating'] = receivedRating;
    data['given_rating'] = givenRating;
    data['given_comment'] = givenComment;
    data['extra_km_charge'] = this.extraKmCharge;
    data['extra_min_charge'] = this.extraMinCharge;
    data['toll_parking_charge'] = this.tollParkingCharge;
    data['tax_amount'] = this.taxAmount;
    data['remaining_payment'] = this.remainingPayment;
    data['extra_advance_amount_taken_by_driver'] =
        this.extraAdvanceAmountTakenByDriver;


    return data;
  }
}

class Stops {
  String? latitude;
  String? location;
  String? longitude;

  Stops({this.latitude, this.location, this.longitude});

  Stops.fromJson(Map<String, dynamic> json) {
    latitude = json['latitude'].toString();
    location = json['location'].toString();
    longitude = json['longitude'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['latitude'] = latitude;
    data['location'] = location;
    data['longitude'] = longitude;
    return data;
  }
}

class UserInfo {
  String? name;
  String? email;
  String? phone;

  UserInfo({this.name, this.email, this.phone});

  UserInfo.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['email'] = email;
    data['phone'] = phone;
    return data;
  }
}

class PackageDetails {
  int? id;
  int? hours;
  int? kilometers;
  String? status;
  String? updatedAt;
  String? createdAt;

  PackageDetails({this.id, this.hours, this.kilometers, this.status, this.updatedAt, this.createdAt});

  PackageDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    hours = json['hours'];
    kilometers = json['kilometers'];
    status = json['status'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['hours'] = this.hours;
    data['kilometers'] = this.kilometers;
    data['status'] = this.status;
    data['updated_at'] = this.updatedAt;
    data['created_at'] = this.createdAt;
    return data;
  }
}
