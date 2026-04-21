class TripModel {
  final String id;
  final String userId;
  final String title;
  final String destination;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String? coverImageUrl;
  final double budget;
  final double? rating;
  final TripStatus status;
  final List<String> activities;
  final String? weatherInfo;
  final DateTime createdAt;

  TripModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.destination,
    required this.description,
    required this.startDate,
    required this.endDate,
    this.coverImageUrl,
    required this.budget,
    this.rating,
    required this.status,
    this.activities = const [],
    this.weatherInfo,
    required this.createdAt,
  });

  factory TripModel.fromMap(Map<String, dynamic> map) {
    return TripModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      destination: map['destination'] ?? '',
      description: map['description'] ?? '',
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      coverImageUrl: map['coverImageUrl'],
      budget: (map['budget'] ?? 0).toDouble(),
      rating: map['rating']?.toDouble(),
      status: TripStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => TripStatus.planned,
      ),
      activities: List<String>.from(map['activities'] ?? []),
      weatherInfo: map['weatherInfo'],
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'destination': destination,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'coverImageUrl': coverImageUrl,
      'budget': budget,
      'rating': rating,
      'status': status.name,
      'activities': activities,
      'weatherInfo': weatherInfo,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

enum TripStatus { planned, ongoing, completed, cancelled }