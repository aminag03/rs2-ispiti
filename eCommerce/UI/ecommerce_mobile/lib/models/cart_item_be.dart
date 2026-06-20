import 'package:json_annotation/json_annotation.dart';

part 'cart_item_be.g.dart';

@JsonSerializable()
class CartItemBE {
  final int id;
  final int cartId;
  final int productId;
  final int quantity;
  final DateTime? addedAt;
  final DateTime? updatedAt;

  CartItemBE({
    this.id = 0,
    this.cartId = 0,
    this.productId = 0,
    this.quantity = 0,
    this.addedAt,
    this.updatedAt,
  });

  factory CartItemBE.fromJson(Map<String, dynamic> json) =>
      _$CartItemBEFromJson(json);

  Map<String, dynamic> toJson() => _$CartItemBEToJson(this);
}