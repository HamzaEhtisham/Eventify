import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final DateTime date;
  final String location;
  final double price;
  final String category;
  final int totalSlots;
  final int bookedSlots;
  final bool isFeatured;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.date,
    required this.location,
    required this.price,
    required this.category,
    required this.totalSlots,
    required this.bookedSlots,
    required this.isFeatured,
  });

  int get availableSlots => totalSlots - bookedSlots;
  bool get isSoldOut => availableSlots <= 0;

  // Factory to create Event from Firestore document
  factory Event.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Event(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      location: data['location'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      category: data['category'] ?? 'General',
      totalSlots: data['totalSlots'] ?? 0,
      bookedSlots: data['bookedSlots'] ?? 0,
      isFeatured: data['isFeatured'] ?? false,
    );
  }

  // Convert to Map for saving in Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'date': Timestamp.fromDate(date),
      'location': location,
      'price': price,
      'category': category,
      'totalSlots': totalSlots,
      'bookedSlots': bookedSlots,
      'isFeatured': isFeatured,
    };
  }
}
