// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CartEvent _$CartEventFromJson(Map<String, dynamic> json) => CartEvent(
  id: (json['id'] as num).toInt(),
  userId: (json['userId'] as num).toInt(),
  userName: json['userName'] as String? ?? '',
  cartId: (json['cartId'] as num).toInt(),
  cartItemId: (json['cartItemId'] as num?)?.toInt(),
  eventType: $enumDecode(_$EventTypeEnumMap, json['eventType']),
  productName: json['productName'] as String?,
  price: (json['price'] as num?)?.toDouble(),
  oldQuantity: (json['oldQuantity'] as num?)?.toInt(),
  newQuantity: (json['newQuantity'] as num?)?.toInt(),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$CartEventToJson(CartEvent instance) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'userName': instance.userName,
  'cartId': instance.cartId,
  'cartItemId': instance.cartItemId,
  'eventType': _$EventTypeEnumMap[instance.eventType]!,
  'productName': instance.productName,
  'price': instance.price,
  'oldQuantity': instance.oldQuantity,
  'newQuantity': instance.newQuantity,
  'createdAt': instance.createdAt?.toIso8601String(),
  'updatedAt': instance.updatedAt?.toIso8601String(),
};

const _$EventTypeEnumMap = {
  EventType.DodavanjeProizvoda: 0,
  EventType.UklanjanjeProizvoda: 1,
  EventType.PromjenaKolicine: 2,
  EventType.CiscenjeKorpe: 3,
  EventType.Checkout: 4,
};
