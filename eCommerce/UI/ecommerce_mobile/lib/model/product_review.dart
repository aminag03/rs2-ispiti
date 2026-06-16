import 'package:json_annotation/json_annotation.dart';
import 'asset.dart';

part 'product_review.g.dart';

@JsonSerializable()
class ProductReview {
  final int id;
  final int userId;
  final String userName;
  final int productId;
  final String productName;
  final bool isApproved;
  final int rating;
  final String comment;
  final double? productPrice; 
  final List<Asset> assets;
  final DateTime? createdAt;

  ProductReview({
    this.id = 0,
    this.userId = 0,
    this.userName = '',
    this.productId = 0,
    this.productName = '',
    this.isApproved = true,
    this.rating = 0,
    this.comment = '',
    this.productPrice,
    this.createdAt,
    this.assets = const [],
  });

  factory ProductReview.fromJson(Map<String, dynamic> json) => _$ProductReviewFromJson(json);

  Map<String, dynamic> toJson() => _$ProductReviewToJson(this);
} 