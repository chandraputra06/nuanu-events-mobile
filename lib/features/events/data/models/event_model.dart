enum EventStatus {
  draft(0, 'Draft'),
  published(1, 'Published'),
  cancelled(2, 'Cancelled');

  const EventStatus(this.value, this.label);

  factory EventStatus.fromValue(int value) =>
      values.firstWhere((status) => status.value == value);

  final int value;
  final String label;
}

class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.category,
    required this.zone,
    required this.price,
    required this.capacity,
    required this.status,
    required this.imageUrl,
    required this.eventDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    final eventDate = json['event_date'] as String?;
    return EventModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      zone: json['zone'] as String,
      price: json['price'] as int,
      capacity: json['capacity'] as int,
      status: EventStatus.fromValue(json['status'] as int),
      imageUrl: json['image_url'] as String?,
      eventDate: eventDate == null ? null : DateTime.parse(eventDate).toLocal(),
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
    );
  }

  final String id;
  final String title;
  final String category;
  final String zone;
  final int price;
  final int capacity;
  final EventStatus status;
  final String? imageUrl;
  final DateTime? eventDate;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class EventRequest {
  const EventRequest({
    required this.title,
    required this.category,
    required this.zone,
    required this.price,
    required this.capacity,
    required this.status,
    required this.imageUrl,
    required this.eventDate,
  });

  final String title;
  final String category;
  final String zone;
  final int price;
  final int capacity;
  final EventStatus status;
  final String? imageUrl;
  final DateTime? eventDate;

  Map<String, dynamic> toJson() => {
    'title': title.trim(),
    'category': category.trim(),
    'zone': zone.trim(),
    'price': price,
    'capacity': capacity,
    'status': status.value,
    'image_url': imageUrl,
    'event_date': eventDate?.toUtc().toIso8601String(),
  };
}
