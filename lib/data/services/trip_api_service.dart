import 'package:dio/dio.dart';
import '../models/trip_model.dart';
import 'local_storage_service.dart';

class TripApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // ═══════════════════════════════════════
  // GET TRIPS
  // ═══════════════════════════════════════
  Future<List<TripModel>> getTrips(String userId) async {
    try {
      final response = await _dio.get(
        '/posts',
        queryParameters: {'_limit': 5},
      );

      if (response.statusCode == 200) {
        // API connected - load from local storage
        final localTrips = await LocalStorageService.getTrips();
        if (localTrips.isNotEmpty) {
          return localTrips;
        }
        // Return mock if nothing saved yet
        return _mockTrips(userId);
      }
    } on DioException catch (_) {
      // Offline - load from Hive cache
      final cached = await LocalStorageService.getTrips();
      if (cached.isNotEmpty) return cached;
    }
    return _mockTrips(userId);
  }

  // ═══════════════════════════════════════
  // CREATE TRIP
  // ═══════════════════════════════════════
  Future<TripModel?> createTrip(TripModel trip) async {
    try {
      // POST to API
      await _dio.post(
        '/posts',
        data: {
          'title': trip.title,
          'body': trip.description,
          'userId': 1,
        },
      );
    } on DioException catch (_) {
      // API failed - save locally only
    }

    // Always save to Hive
    final currentTrips = await LocalStorageService.getTrips();
    currentTrips.insert(0, trip);
    await LocalStorageService.saveTrips(currentTrips);
    await LocalStorageService.saveTrip(trip);

    return trip;
  }

  // ═══════════════════════════════════════
  // UPDATE TRIP
  // ═══════════════════════════════════════
  Future<bool> updateTrip(TripModel trip) async {
    try {
      await _dio.put(
        '/posts/1',
        data: {
          'title': trip.title,
          'body': trip.description,
        },
      );
    } on DioException catch (_) {
      // Save locally anyway
    }

    // Update in Hive
    final trips = await LocalStorageService.getTrips();
    final index = trips.indexWhere((t) => t.id == trip.id);
    if (index != -1) {
      trips[index] = trip;
      await LocalStorageService.saveTrips(trips);
    }
    return true;
  }

  // ═══════════════════════════════════════
  // DELETE TRIP
  // ═══════════════════════════════════════
  Future<bool> deleteTrip(String tripId) async {
    try {
      await _dio.delete('/posts/1');
    } on DioException catch (_) {
      // Delete locally anyway
    }

    final trips = await LocalStorageService.getTrips();
    trips.removeWhere((t) => t.id == tripId);
    await LocalStorageService.saveTrips(trips);
    await LocalStorageService.deleteTrip(tripId);
    return true;
  }

  // ─── Mock Data ────────────────────────
  List<TripModel> _mockTrips(String userId) {
    return [
      TripModel(
        id: 'trip_1',
        userId: userId,
        title: 'Summer in Paris',
        destination: 'Paris, France',
        description: 'Exploring the city of lights.',
        startDate: DateTime.now().add(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 17)),
        budget: 3000,
        status: TripStatus.planned,
        activities: ['Eiffel Tower', 'Louvre', 'Seine Cruise'],
        createdAt: DateTime.now(),
      ),
      TripModel(
        id: 'trip_2',
        userId: userId,
        title: 'Tokyo Adventure',
        destination: 'Tokyo, Japan',
        description: 'Japanese culture and cuisine.',
        startDate: DateTime.now().subtract(const Duration(days: 2)),
        endDate: DateTime.now().add(const Duration(days: 5)),
        budget: 4500,
        status: TripStatus.ongoing,
        activities: ['Shibuya', 'Mount Fuji', 'Sushi Class'],
        rating: 4.5,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      TripModel(
        id: 'trip_3',
        userId: userId,
        title: 'NYC Weekend',
        destination: 'New York, USA',
        description: 'The city that never sleeps!',
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        endDate: DateTime.now().subtract(const Duration(days: 27)),
        budget: 2000,
        status: TripStatus.completed,
        activities: ['Central Park', 'Times Square', 'Brooklyn Bridge'],
        rating: 5.0,
        createdAt: DateTime.now().subtract(const Duration(days: 60)),
      ),
    ];
  }
}