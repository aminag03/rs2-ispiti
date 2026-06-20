// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_be.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartBE _$CartBEFromJson(Map<String, dynamic> json) => CartBE(
  id: (json['id'] as num?)?.toInt() ?? 0,
  userId: (json['userId'] as num?)?.toInt() ?? 0,
  sessionId: json['sessionId'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
  cartItems:
      (json['cartItems'] as List<dynamic>?)
          ?.map((e) => CartItemBE.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$CartBEToJson(CartBE instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'sessionId': instance.sessionId,
  'createdAt': instance.createdAt?.toIso8601String(),
  'updatedAt': instance.updatedAt?.toIso8601String(),
  'cartItems': instance.cartItems,
};
