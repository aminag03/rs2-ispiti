import 'package:json_annotation/json_annotation.dart';

part 'cart_event.g.dart';

enum EventType {
  @JsonValue(0)
  DodavanjeProizvoda,
  @JsonValue(1)
  UklanjanjeProizvoda,
  @JsonValue(2)
  PromjenaKolicine,
  @JsonValue(3)
  CiscenjeKorpe,
  @JsonValue(4)
  Checkout,
}

@JsonSerializable()
class CartEvent {
  final int id;
  final int userId;
  final String userName;
  final int cartId;
  final int? cartItemId;
  final EventType eventType;
  final String? productName;
  final double? price;
  final int? oldQuantity;
  final int? newQuantity;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  CartEvent({
    required this.id,
    required this.userId,
    this.userName = '',
    required this.cartId,
    this.cartItemId,
    required this.eventType,
    this.productName,
    this.price,
    this.oldQuantity,
    this.newQuantity,
    this.createdAt,
    this.updatedAt,
  });

  factory CartEvent.fromJson(Map<String, dynamic> json) => _$CartEventFromJson(json);

  Map<String, dynamic> toJson() => _$CartEventToJson(this);
}
