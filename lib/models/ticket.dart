import 'package:cloud_firestore/cloud_firestore.dart';

class Ticket {
  final String id;
  final String eventId;
  final String eventTitle;
  final DateTime eventDate;
  final String eventLocation;
  final double price;
  final int seatsBooked;
  final String userId;
  final DateTime bookingTime;
  final String qrCodeValue;

  Ticket({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.eventDate,
    required this.eventLocation,
    required this.price,
    required this.seatsBooked,
    required this.userId,
    required this.bookingTime,
    required this.qrCodeValue,
  });

  // Factory to create Ticket from Firestore document
  factory Ticket.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Ticket(
      id: doc.id,
      eventId: data['eventId'] ?? '',
      eventTitle: data['eventTitle'] ?? '',
      eventDate: (data['eventDate'] as Timestamp).toDate(),
      eventLocation: data['eventLocation'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      seatsBooked: data['seatsBooked'] ?? 1,
      userId: data['userId'] ?? '',
      bookingTime: (data['bookingTime'] as Timestamp).toDate(),
      qrCodeValue: data['qrCodeValue'] ?? '',
    );
  }

  // Convert to Map for saving in Firestore
  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'eventTitle': eventTitle,
      'eventDate': Timestamp.fromDate(eventDate),
      'eventLocation': eventLocation,
      'price': price,
      'seatsBooked': seatsBooked,
      'userId': userId,
      'bookingTime': Timestamp.fromDate(bookingTime),
      'qrCodeValue': qrCodeValue,
    };
  }
}
