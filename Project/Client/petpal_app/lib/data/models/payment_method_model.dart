class PaymentMethod {
  final String id;
  final String type;
  final String details;

  PaymentMethod({required this.id, required this.type, required this.details});

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
    id: json['id']?.toString() ?? '',
    type: json['type'] as String? ?? '',
    details: json['details'] as String? ?? '',
  );

  String get displayLabel {
    if (type.toUpperCase() == 'PAYPAL') {
      final emailMatch = RegExp(r'"email"\s*:\s*"([^"]+)"').firstMatch(details);
      return 'PayPal — ${emailMatch?.group(1) ?? details}';
    }
    final last4Match = RegExp(r'"last4"\s*:\s*"(\d{4})"').firstMatch(details);
    final expiryMatch = RegExp(r'"expiry"\s*:\s*"([^"]+)"').firstMatch(details);
    if (last4Match != null) {
      return 'Tarjeta **** ${last4Match.group(1)} (${expiryMatch?.group(1) ?? ''})';
    }
    return '$type — $details';
  }
}
