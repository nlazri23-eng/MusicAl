import '../models/subscription.dart';
import '../models/enums.dart';
import '../repositories/payment_repository.dart';

class PaymentService {
  final PaymentRepository _paymentRepository;

  PaymentService({required PaymentRepository paymentRepository})
      : _paymentRepository = paymentRepository;

  Future<Subscription?> getActiveSubscription(String businessId) =>
      _paymentRepository.getActiveSubscription(businessId);

  Future<Subscription> createSubscription({
    required String businessId,
    required PlanType plan,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final subscription = Subscription(
      subscriptionId:
          '${businessId}_${startDate.millisecondsSinceEpoch}',
      businessId: businessId,
      plan: plan,
      startDate: startDate,
      endDate: endDate,
      status: PaymentStatus.pending,
    );
    await _paymentRepository.createSubscription(subscription);
    return subscription;
  }

  Future<void> confirmPayment(String subscriptionId) async {
    final subscription =
        await _paymentRepository.getSubscription(subscriptionId);
    if (subscription == null) return;
    final updated = Subscription(
      subscriptionId: subscription.subscriptionId,
      businessId: subscription.businessId,
      plan: subscription.plan,
      startDate: subscription.startDate,
      endDate: subscription.endDate,
      status: PaymentStatus.completed,
    );
    await _paymentRepository.updateSubscription(updated);
  }

  Future<void> cancelSubscription(String subscriptionId) async {
    final subscription =
        await _paymentRepository.getSubscription(subscriptionId);
    if (subscription == null) return;
    final updated = Subscription(
      subscriptionId: subscription.subscriptionId,
      businessId: subscription.businessId,
      plan: subscription.plan,
      startDate: subscription.startDate,
      endDate: subscription.endDate,
      status: PaymentStatus.refunded,
    );
    await _paymentRepository.updateSubscription(updated);
  }

  Future<List<Map<String, dynamic>>> getInvoices(String businessId) =>
      _paymentRepository.getInvoices(businessId);
}
