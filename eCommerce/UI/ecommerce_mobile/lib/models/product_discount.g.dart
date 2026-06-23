// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_discount.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDiscount _$ProductDiscountFromJson(Map<String, dynamic> json) =>
    ProductDiscount(
      id: (json['id'] as num).toInt(),
      productId: (json['productId'] as num).toInt(),
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      validFrom: DateTime.parse(json['validFrom'] as String),
      validTo: DateTime.parse(json['validTo'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      totalSaved: (json['totalSaved'] as num?)?.toDouble() ?? 0,
      oldPrice: (json['oldPrice'] as num?)?.toDouble() ?? 0,
      newPrice: (json['newPrice'] as num?)?.toDouble() ?? 0,
      productName: json['productName'] as String? ?? '',
      assets:
          (json['assets'] as List<dynamic>?)
              ?.map((e) => Asset.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ProductDiscountToJson(ProductDiscount instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'discount': instance.discount,
      'validFrom': instance.validFrom.toIso8601String(),
      'validTo': instance.validTo.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'totalSaved': instance.totalSaved,
      'oldPrice': instance.oldPrice,
      'newPrice': instance.newPrice,
      'productName': instance.productName,
      'assets': instance.assets,
    };
