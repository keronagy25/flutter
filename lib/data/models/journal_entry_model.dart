class JournalEntryModel {
  final String id;
  final String tripId;
  final String userId;
  final String title;
  final String content;
  final List<String> imageUrls;
  final String? location;
  final double? mood; // 1-5
  final DateTime date;
  final DateTime createdAt;

  JournalEntryModel({
    required this.id,
    required this.tripId,
    required this.userId,
    required this.title,
    required this.content,
    this.imageUrls = const [],
    this.location,
    this.mood,
    required this.date,
    required this.createdAt,
  });

  factory JournalEntryModel.fromMap(Map<String, dynamic> map) {
    return JournalEntryModel(
      id: map['id'] ?? '',
      tripId: map['tripId'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      location: map['location'],
      mood: map['mood']?.toDouble(),
      date: DateTime.parse(map['date']),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'userId': userId,
      'title': title,
      'content': content,
      'imageUrls': imageUrls,
      'location': location,
      'mood': mood,
      'date': date.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}