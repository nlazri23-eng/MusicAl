import '../models/promotion.dart';
import '../repositories/promotion_repository.dart';

class PromotionService {
  final PromotionRepository _promotionRepository;

  PromotionService({required PromotionRepository promotionRepository})
      : _promotionRepository = promotionRepository;

  Future<List<Promotion>> getPromotionsForBusiness(String businessId) =>
      _promotionRepository.getPromotionsByBusiness(businessId);

  Future<void> createPromotion(Promotion promotion) =>
      _promotionRepository.createPromotion(promotion);

  Future<void> updatePromotion(Promotion promotion) =>
      _promotionRepository.updatePromotion(promotion);

  Future<void> deletePromotion(String promoId) =>
      _promotionRepository.deletePromotion(promoId);

  Future<void> trackClick(String promoId) =>
      _promotionRepository.incrementClickCount(promoId);

  Future<List<Promotion>> getActivePromotions(String businessId) async {
    final all = await _promotionRepository.getPromotionsByBusiness(businessId);
    return all.where((p) => p.isActive).toList();
  }

  Future<void> schedulePromotion({
    required String promoId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final promo = await _promotionRepository.getPromotion(promoId);
    if (promo == null) return;
    final scheduled = Promotion(
      promoId: promo.promoId,
      businessId: promo.businessId,
      title: promo.title,
      description: promo.description,
      startDate: startDate,
      endDate: endDate,
      isScheduled: true,
      clickCount: promo.clickCount,
    );
    await _promotionRepository.updatePromotion(scheduled);
  }
}
