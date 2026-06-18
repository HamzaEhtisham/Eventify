import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ticket.dart';
import 'package:uuid/uuid.dart';

class BookingProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<Ticket> _userTickets = [];
  bool _isBooking = false;
  bool _isLoadingTickets = false;

  List<Ticket> get userTickets => _userTickets;
  bool get isBooking => _isBooking;
  bool get isLoadingTickets => _isLoadingTickets;

  // Book tickets
  Future<bool> bookTicket({
    required String userId,
    required String eventId,
    required String eventTitle,
    required DateTime eventDate,
    required String eventLocation,
    required double price,
    required int seatsCount,
  }) async {
    _isBooking = true;
    notifyListeners();

    try {
      final eventRef = _db.collection('events').doc(eventId);
      final ticketRef = _db.collection('tickets').doc();

      final success = await _db.runTransaction<bool>((transaction) async {
        final eventSnapshot = await transaction.get(eventRef);
        if (!eventSnapshot.exists) {
          return false;
        }

        final currentBooked = eventSnapshot.data()?['bookedSlots'] ?? 0;
        final totalSlots = eventSnapshot.data()?['totalSlots'] ?? 0;
        final available = totalSlots - currentBooked;

        if (available < seatsCount) {
          return false;
        }

        transaction.update(eventRef, {
          'bookedSlots': currentBooked + seatsCount,
        });

        final qrCodeString = 'TICKET-${const Uuid().v4().substring(0, 8).toUpperCase()}-$userId';

        final newTicket = Ticket(
          id: ticketRef.id,
          eventId: eventId,
          eventTitle: eventTitle,
          eventDate: eventDate,
          eventLocation: eventLocation,
          price: price * seatsCount,
          seatsBooked: seatsCount,
          userId: userId,
          bookingTime: DateTime.now(),
          qrCodeValue: qrCodeString,
        );

        transaction.set(ticketRef, newTicket.toMap());
        return true;
      });

      if (success) {
        await fetchUserTickets(userId);
      }
      
      _isBooking = false;
      notifyListeners();
      return success;
    } catch (e) {
      debugPrint('Booking error: $e');
      _isBooking = false;
      notifyListeners();
      return false;
    }
  }

  // Fetch user tickets
  Future<void> fetchUserTickets(String userId) async {
    _isLoadingTickets = true;
    notifyListeners();

    try {
      final snapshot = await _db
          .collection('tickets')
          .where('userId', isEqualTo: userId)
          .orderBy('bookingTime', descending: true)
          .get();

      _userTickets = snapshot.docs.map((doc) => Ticket.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error fetching user tickets: $e');
    } finally {
      _isLoadingTickets = false;
      notifyListeners();
    }
  }
}
