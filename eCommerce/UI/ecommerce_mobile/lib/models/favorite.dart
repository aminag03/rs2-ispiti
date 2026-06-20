import 'package:json_annotation/json_annotation.dart';

part 'favorite.g.dart';

@JsonSerializable()
class Favorite {
  final int id;
  final int productId;
  final String productName;
  final int userId;
  final String userName;
  final DateTime? createdAt;

  Favorite({
    this.id = 0,
    this.productId = 0,
    this.productName = '',
    this.userId = 0,
    this.userName = '',
    this.createdAt
  });

  factory Favorite.fromJson(Map<String, dynamic> json) =>
      _$FavoriteFromJson(json);

  Map<String, dynamic> toJson() => _$FavoriteToJson(this);
}