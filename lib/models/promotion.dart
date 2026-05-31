
class Promotion {
  final String promoId;
  final String businessId;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final bool isScheduled;
  int clickCount;

  Promotion({
    required this.promoId,
    required this.businessId,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    this.isScheduled = false,
    this.clickCount = 0,
  });

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  Map<String, dynamic> toJson() => {
        'promoId': promoId,
        'businessId': businessId,
        'title': title,
        'description': description,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'isScheduled': isScheduled,
        'clickCount': clickCount,
      };

  factory Promotion.fromJson(Map<String, dynamic> json) => Promotion(
        promoId: json['promoId'] as String,
        businessId: json['businessId'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        isScheduled: json['isScheduled'] as bool? ?? false,
        clickCount: json['clickCount'] as int? ?? 0,
      );
}
