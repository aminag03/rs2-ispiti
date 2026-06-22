import 'package:json_annotation/json_annotation.dart';

import 'cart_item_be.dart';

part 'cart_be.g.dart';

@JsonSerializable()
class CartBE {
  final int id;
  final int userId;
  final String? sessionId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<CartItemBE> cartItems;

  CartBE({
    required this.id,
    required this.userId,
    this.sessionId,
    this.createdAt,
    this.updatedAt,
    this.cartItems = const [],
  });

  factory CartBE.fromJson(Map<String, dynamic> json) => _$CartBEFromJson(json);

  Map<String, dynamic> toJson() => _$CartBEToJson(this);
}
