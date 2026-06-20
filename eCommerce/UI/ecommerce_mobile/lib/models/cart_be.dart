import 'package:ecommerce_mobile/models/cart_item_be.dart';
import 'package:json_annotation/json_annotation.dart';

part 'cart_be.g.dart';

@JsonSerializable()
class CartBE {
  final int id;
  final int userId;
  final String? sessionId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  List<CartItemBE> cartItems = [];

  CartBE({
    this.id = 0,
    this.userId = 0,
    this.sessionId,
    this.createdAt,
    this.updatedAt,
    this.cartItems = const [],
  });

  factory CartBE.fromJson(Map<String, dynamic> json) =>
      _$CartBEFromJson(json);

  Map<String, dynamic> toJson() => _$CartBEToJson(this);
}