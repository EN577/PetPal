class SavedPayment {
  final String id;
  final String cardNumber;
  final String expiryDate; 
  final String cardHolder;

  SavedPayment({
    required this.id,
    required this.cardNumber,
    required this.expiryDate,
    required this.cardHolder,
  });

  String get maskedNumber => '**** **** **** $cardNumber';
}
