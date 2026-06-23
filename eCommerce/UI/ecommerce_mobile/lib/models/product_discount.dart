import 'package:ecommerce_mobile/models/asset.dart';
import 'package:ecommerce_mobile/models/product.dart';
import 'package:json_annotation/json_annotation.dart';

part 'product_discount.g.dart';

@JsonSerializable()
class ProductDiscount {
  final int id;
  final int productId;
  final double discount;
  final DateTime validFrom;
  final DateTime validTo;
  final DateTime createdAt;
  final double totalSaved;
  final double oldPrice;
  final double newPrice;
  final String productName;
  final List<Asset> assets;

  ProductDiscount({
    required this.id,
    required this.productId,
    this.discount = 0,
    required this.validFrom,
    required this.validTo,
    required this.createdAt,
    this.totalSaved = 0,
    this.oldPrice = 0,
    this.newPrice = 0,
    this.productName = '',
    this.assets = const [],
  });

  factory ProductDiscount.fromJson(Map<String, dynamic> json) =>
      _$ProductDiscountFromJson(json);

  Map<String, dynamic> toJson() => _$ProductDiscountToJson(this);
}