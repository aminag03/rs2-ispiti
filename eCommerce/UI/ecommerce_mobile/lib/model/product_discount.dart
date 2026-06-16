import 'package:json_annotation/json_annotation.dart';
import 'asset.dart';

part 'product_discount.g.dart';

@JsonSerializable()
class ProductDiscount {
  final int id;
  final double discount;
  final int productId;
  final String productName;
  final DateTime? createdAt;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final double oldProductPrice;
  final double newProductPrice;
  final List<Asset> assets;

  ProductDiscount({
    this.id = 0,
    this.discount = 0,
    this.productId = 0,
    this.productName = '',
    this.createdAt,
    this.validFrom,
    this.validUntil,
    this.oldProductPrice = 0,
    this.newProductPrice = 0,
    this.assets = const [],
  });

  factory ProductDiscount.fromJson(Map<String, dynamic> json) => _$ProductDiscountFromJson(json);

  Map<String, dynamic> toJson() => _$ProductDiscountToJson(this);
} 