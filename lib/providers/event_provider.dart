import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event.dart';

class EventProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<Event> _events = [];
  Set<String> _favoriteIds = {};
  bool _isLoading = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  List<Event> get events {
    return _events.where((event) {
      final matchesCategory = _selectedCategory == 'All' || event.category == _selectedCategory;
      final matchesSearch = event.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          event.location.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<Event> get featuredEvents {
    return _events.where((e) => e.isFeatured).toList();
  }

  List<Event> get favoriteEvents {
    return _events.where((e) => _favoriteIds.contains(e.id)).toList();
  }

  List<Event> get allEvents => List.unmodifiable(_events);

  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  bool isFavorite(String eventId) {
    return _favoriteIds.contains(eventId);
  }

  Future<void> fetchEvents() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _db.collection('events').get();
      
      if (snapshot.docs.isEmpty) {
        await _seedMockEvents();
        _isLoading = false;
        await fetchEvents();
        return;
      }

      _events = snapshot.docs.map((doc) => Event.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error fetching events: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFavorites(String userId) async {
    try {
      final snapshot = await _db.collection('users').doc(userId).collection('favorites').get();
      _favoriteIds = snapshot.docs.map((doc) => doc.id).toSet();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching favorites: $e');
    }
  }

  Future<void> toggleFavorite(String userId, String eventId) async {
    final docRef = _db.collection('users').doc(userId).collection('favorites').doc(eventId);
    
    if (_favoriteIds.contains(eventId)) {
      _favoriteIds.remove(eventId);
      notifyListeners();
      try {
        await docRef.delete();
      } catch (e) {
        _favoriteIds.add(eventId);
        notifyListeners();
        debugPrint('Error removing favorite: $e');
      }
    } else {
      _favoriteIds.add(eventId);
      notifyListeners();
      try {
        await docRef.set({'addedAt': Timestamp.now()});
      } catch (e) {
        _favoriteIds.remove(eventId);
        notifyListeners();
        debugPrint('Error adding favorite: $e');
      }
    }
  }

  Future<void> _seedMockEvents() async {
    final batch = _db.batch();
    final dummyEvents = _getOfflineDummyEventsJson();

    for (var ev in dummyEvents) {
      final docRef = _db.collection('events').doc();
      batch.set(docRef, ev);
    }
    
    try {
      await batch.commit();
    } catch (e) {
      debugPrint('Error seeding events: $e');
    }
  }

  List<Map<String, dynamic>> _getOfflineDummyEventsJson() {
    return [
      {
        'title': 'Starlight Symphony',
        'description': 'An evening of classical masterpieces under the stars at the grand open-air amphitheater.',
        'imageUrl': 'https://images.unsplash.com/photo-1465847899084-d164df4dedc6?auto=format&fit=crop&q=80&w=800',
        'date': Timestamp.fromDate(DateTime.now().add(const Duration(days: 12))),
        'location': 'Symphony Gardens Amphitheater, NY',
        'price': 45.0,
        'category': 'Music',
        'totalSlots': 120,
        'bookedSlots': 24,
        'isFeatured': true,
      },
      {
        'title': 'TechNEXT Summit 2026',
        'description': 'Join industry giants and visionaries as they discuss AI, quantum computing, and the future of the web.',
        'imageUrl': 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?auto=format&fit=crop&q=80&w=800',
        'date': Timestamp.fromDate(DateTime.now().add(const Duration(days: 35))),
        'location': 'Silicon Innovation Hub, CA',
        'price': 99.00,
        'category': 'Tech',
        'totalSlots': 500,
        'bookedSlots': 412,
        'isFeatured': true,
      },
      {
        'title': 'Artisan Food & Wine Fest',
        'description': 'Indulge in authentic local food stalls, fine wine tasting workshops, and gourmet cooking demonstrations.',
        'imageUrl': 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&q=80&w=800',
        'date': Timestamp.fromDate(DateTime.now().add(const Duration(days: 5))),
        'location': 'Culinary Square, Austin, TX',
        'price': 25.00,
        'category': 'Food',
        'totalSlots': 200,
        'bookedSlots': 195,
        'isFeatured': false,
      },
      {
        'title': 'Championship Polo Cup',
        'description': 'Witness the annual championship match between the country\'s top-seeded polo clubs.',
        'imageUrl': 'https://images.unsplash.com/photo-1518622358385-8ea7d0794bf6?auto=format&fit=crop&q=80&w=800',
        'date': Timestamp.fromDate(DateTime.now().add(const Duration(days: 19))),
        'location': 'Royal Polo Grounds, Wellington',
        'price': 35.0,
        'category': 'Sports',
        'totalSlots': 150,
        'bookedSlots': 60,
        'isFeatured': false,
      },
    ];
  }

  Future<void> addEvent(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      final docRef = _db.collection('events').doc();
      await docRef.set({
        ...data,
        'date': Timestamp.fromDate(data['date']),
        'bookedSlots': 0,
      });
      await fetchEvents();
    } catch (e) {
      debugPrint('Error adding event: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateEvent(String eventId, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updateData = Map<String, dynamic>.from(data);
      if (updateData.containsKey('date') && updateData['date'] is DateTime) {
        updateData['date'] = Timestamp.fromDate(updateData['date']);
      }
      await _db.collection('events').doc(eventId).update(updateData);
      await fetchEvents();
    } catch (e) {
      debugPrint('Error updating event: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteEvent(String eventId) async {
    try {
      await _db.collection('events').doc(eventId).delete();
      _events.removeWhere((e) => e.id == eventId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting event: $e');
    }
  }
}
