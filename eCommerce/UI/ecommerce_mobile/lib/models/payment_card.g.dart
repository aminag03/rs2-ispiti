// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentCard _$PaymentCardFromJson(Map<String, dynamic> json) => PaymentCard(
  id: (json['id'] as num).toInt(),
  cardNumber: json['cardNumber'] as String? ?? '',
  userId: (json['userId'] as num?)?.toInt() ?? 0,
  cvc: (json['cvc'] as num?)?.toInt() ?? 0,
  startAmount: (json['startAmount'] as num?)?.toDouble() ?? 0,
  validUntil: DateTime.parse(json['validUntil'] as String),
);

Map<String, dynamic> _$PaymentCardToJson(PaymentCard instance) =>
    <String, dynamic>{
      'id': instance.id,
      'cardNumber': instance.cardNumber,
      'userId': instance.userId,
      'cvc': instance.cvc,
      'startAmount': instance.startAmount,
      'validUntil': instance.validUntil.toIso8601String(),
    };
