import 'package:json_annotation/json_annotation.dart';

part 'payment_card.g.dart';

@JsonSerializable()
class PaymentCard {
  final int id;
  final String cardNumber;
  final int userId;
  final int cvc;
  final double startAmount;
  final DateTime validUntil;

  PaymentCard({
    required this.id,
    this.cardNumber = '',
    this.userId = 0,
    this.cvc = 0,
    this.startAmount = 0,
    required this.validUntil,
  });

  factory PaymentCard.fromJson(Map<String, dynamic> json) =>
      _$PaymentCardFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentCardToJson(this);
}
