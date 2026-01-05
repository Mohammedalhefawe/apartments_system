import 'package:untitled2/models/apartment.dart';

class Reservation {
  final int id;
  final int userId;
  final int apartmentId;
  final DateTime startTime;
  final DateTime endTime;
  final String status; // "معلق", "مقبول", "مرفوض"
  final int totalPrice;
  final Apartment apartment;
  final User? user;

  Reservation({
    required this.id,
    required this.userId,
    required this.apartmentId,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.totalPrice,
    required this.apartment,
    this.user,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      userId: json['user_id'],
      apartmentId: json['apartment_id'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      status: json['status'],
      totalPrice: json['total_price'],
      apartment: Apartment.fromJson(json['apartment']),
      user: json['user'] != null ? User.fromJson(json['user']) : User.empty,
    );
  }
  bool get isPast => endTime.isBefore(DateTime.now());
  bool get isUpcoming => startTime.isAfter(DateTime.now());
  bool get isPending => status == "معلق";
  bool get isAccepted => status == "مقبول";
  bool get isCancelled => status == "ملغى";
}

class User {
  final int id;
  final String firstName;
  final String lastName;
  final String? image;
  final String phoneNumber;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.image,
    required this.phoneNumber,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      image: json['image'],
      phoneNumber: json['phoneNumber'],
    );
  }
  static final User empty = User(
    id: 0,
    firstName: '',
    lastName: '',
    image: null,
    phoneNumber: '',
  );

  bool get isEmpty => id == 0;
}
