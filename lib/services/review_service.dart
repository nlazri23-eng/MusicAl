import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

class ReviewService {
  final FirebaseFirestore _db;

  ReviewService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference get _reviews => _db.collection('reviews');

  Future<void> submitReview(Review review) async {
    await _reviews.doc(review.reviewId).set(review.toJson());
  }

  Future<void> replyToReview(String reviewId, String reply) async {
    await _reviews.doc(reviewId).update({
      'reply': reply,
      'repliedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Review>> getReviewsForBusiness(String businessId) async {
    final snapshot = await _reviews
        .where('businessId', isEqualTo: businessId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((d) => Review.fromJson(d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<double> getAverageRating(String businessId) async {
    final reviews = await getReviewsForBusiness(businessId);
    if (reviews.isEmpty) return 0.0;
    final total = reviews.fold(0.0, (acc, r) => acc + r.rating);
    return total / reviews.length;
  }

  Future<void> deleteReview(String reviewId) async {
    await _reviews.doc(reviewId).delete();
  }
}
