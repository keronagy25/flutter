import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../data/models/trip_model.dart';
import '../data/services/trip_api_service.dart';

class TripProvider extends ChangeNotifier {
  final TripApiService _apiService = TripApiService();
  final _uuid = const Uuid();

  List<TripModel> _trips = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<TripModel> get trips => _trips;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<TripModel> get upcomingTrips =>
      _trips.where((t) => t.status == TripStatus.planned).toList();
  List<TripModel> get completedTrips =>
      _trips.where((t) => t.status == TripStatus.completed).toList();
  List<TripModel> get ongoingTrips =>
      _trips.where((t) => t.status == TripStatus.ongoing).toList();

  // ═══════════════════════════════════════
  // LOAD TRIPS (API + Local Cache)
  // ═══════════════════════════════════════
  Future<void> loadTrips(String userId) async {
    _isLoading = true;
    notifyListeners();

    // ✅ Loads from API first, falls back to Hive
    _trips = await _apiService.getTrips(userId);

    _isLoading = false;
    notifyListeners();
  }

  // ═══════════════════════════════════════
  // CREATE TRIP
  // ═══════════════════════════════════════
  Future<bool> createTrip({
    required String userId,
    required String title,
    required String destination,
    required String description,
    required DateTime startDate,
    required DateTime endDate,
    required double budget,
    String? coverImageUrl,
    List<String> activities = const [],
  }) async {
    _isLoading = true;
    notifyListeners();

    final trip = TripModel(
      id: _uuid.v4(),
      userId: userId,
      title: title,
      destination: destination,
      description: description,
      startDate: startDate,
      endDate: endDate,
      budget: budget,
      coverImageUrl: coverImageUrl,
      status: TripStatus.planned,
      activities: activities,
      createdAt: DateTime.now(),
    );

    // ✅ Save via API service (API + Hive)
    final saved = await _apiService.createTrip(trip);

    if (saved != null) {
      _trips.insert(0, trip);
    }

    _isLoading = false;
    notifyListeners();
    return saved != null;
  }

  // ═══════════════════════════════════════
  // UPDATE STATUS
  // ═══════════════════════════════════════
  Future<bool> updateTripStatus(
    String tripId,
    TripStatus status,
  ) async {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index == -1) return false;

    final old = _trips[index];
    final updated = TripModel(
      id: old.id,
      userId: old.userId,
      title: old.title,
      destination: old.destination,
      description: old.description,
      startDate: old.startDate,
      endDate: old.endDate,
      budget: old.budget,
      coverImageUrl: old.coverImageUrl,
      status: status,
      activities: old.activities,
      rating: old.rating,
      createdAt: old.createdAt,
    );

    // ✅ Update via API + Hive
    await _apiService.updateTrip(updated);
    _trips[index] = updated;
    notifyListeners();
    return true;
  }

  // ═══════════════════════════════════════
  // DELETE TRIP
  // ═══════════════════════════════════════
  Future<bool> deleteTrip(String tripId) async {
    // ✅ Delete from API + Hive
    await _apiService.deleteTrip(tripId);
    _trips.removeWhere((t) => t.id == tripId);
    notifyListeners();
    return true;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}