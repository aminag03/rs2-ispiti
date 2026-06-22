import 'package:json_annotation/json_annotation.dart';

part 'cart_item_be.g.dart';

@JsonSerializable()
class CartItemBE {
  final int id;
  final int cartId;
  final int productId;
  final String productName;
  final double productPrice;
  final int quantity;
  final DateTime? addedAt;
  final DateTime? updatedAt;

  CartItemBE({
    required this.id,
    required this.cartId,
    required this.productId,
    this.productName = '',
    this.productPrice = 0,
    this.quantity = 0,
    this.addedAt,
    this.updatedAt,
  });

  factory CartItemBE.fromJson(Map<String, dynamic> json) => _$CartItemBEFromJson(json);

  Map<String, dynamic> toJson() => _$CartItemBEToJson(this);
}
