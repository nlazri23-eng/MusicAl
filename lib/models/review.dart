class Review {
  final String reviewId;
  final String businessId;
  final String authorId;
  final double rating;
  final String comment;
  final DateTime createdAt;
  String? reply;
  DateTime? repliedAt;

  Review({
    required this.reviewId,
    required this.businessId,
    required this.authorId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.reply,
    this.repliedAt,
  });

  Map<String, dynamic> toJson() => {
        'reviewId': reviewId,
        'businessId': businessId,
        'authorId': authorId,
        'rating': rating,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
        'reply': reply,
        'repliedAt': repliedAt?.toIso8601String(),
      };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        reviewId: json['reviewId'] as String,
        businessId: json['businessId'] as String,
        authorId: json['authorId'] as String,
        rating: (json['rating'] as num).toDouble(),
        comment: json['comment'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        reply: json['reply'] as String?,
        repliedAt: json['repliedAt'] != null
            ? DateTime.parse(json['repliedAt'] as String)
            : null,
      );
}
