// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_item_be.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartItemBE _$CartItemBEFromJson(Map<String, dynamic> json) => CartItemBE(
  id: (json['id'] as num).toInt(),
  cartId: (json['cartId'] as num).toInt(),
  productId: (json['productId'] as num).toInt(),
  productName: json['productName'] as String? ?? '',
  productPrice: (json['productPrice'] as num?)?.toDouble() ?? 0,
  quantity: (json['quantity'] as num?)?.toInt() ?? 0,
  addedAt: json['addedAt'] == null
      ? null
      : DateTime.parse(json['addedAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$CartItemBEToJson(CartItemBE instance) =>
    <String, dynamic>{
      'id': instance.id,
      'cartId': instance.cartId,
      'productId': instance.productId,
      'productName': instance.productName,
      'productPrice': instance.productPrice,
      'quantity': instance.quantity,
      'addedAt': instance.addedAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };
