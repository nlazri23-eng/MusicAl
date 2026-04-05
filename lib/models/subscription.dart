import 'enums.dart';

class Subscription {
  final String subscriptionId;
  final String businessId;
  final PlanType plan;
  final DateTime startDate;
  final DateTime endDate;
  final PaymentStatus status;

  const Subscription({
    required this.subscriptionId,
    required this.businessId,
    required this.plan,
    required this.startDate,
    required this.endDate,
    this.status = PaymentStatus.pending,
  });

  bool get isActive =>
      status == PaymentStatus.completed && DateTime.now().isBefore(endDate);

  Map<String, dynamic> toJson() => {
        'subscriptionId': subscriptionId,
        'businessId': businessId,
        'plan': plan.name,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'status': status.name,
      };

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        subscriptionId: json['subscriptionId'] as String,
        businessId: json['businessId'] as String,
        plan: PlanType.values.byName(json['plan'] as String),
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        status: PaymentStatus.values.byName(json['status'] as String),
      );
}
