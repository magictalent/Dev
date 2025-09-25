class SubscriptionModel {
  final String id;
  final String userId;
  final String planName;
  int? conversations_used;
  final bool isActive;
  final String paymentIntentId;
  final String paymentStatus;
  final int? conversations_available;

  SubscriptionModel({
    required this.id,
    required this.userId,
    required this.planName,
    required this.conversations_used,
    required this.isActive,
    required this.paymentIntentId,
    required this.paymentStatus,
    required this.conversations_available,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      planName: json['subscription_type'] as String,
      conversations_used: json['conversations_used'] as int?,
      isActive: json['is_active'] as bool,
      paymentIntentId: json['payment_intent_id'].toString(),
      paymentStatus: json['payment_status'].toString(),
      conversations_available: json['conversations_available'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'subscription_type': planName,
      'conversations_used': conversations_used,
      'is_active': isActive,
      'payment_intent_id': paymentIntentId,
      'payment_status': paymentStatus,
      'conversations_available': conversations_available,
    };
  }
}
