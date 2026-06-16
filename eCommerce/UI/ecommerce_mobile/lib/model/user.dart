import 'package:json_annotation/json_annotation.dart';
import 'asset.dart';

part 'user.g.dart';
@JsonSerializable()
class User {
  final int id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;
  final String? phoneNumber;

  User({
    this.id = 0,
    this.firstName = '',
    this.lastName = '',
    this.username = '',
    this.email = '',
    this.isActive = true,
    this.createdAt,
    this.lastLoginAt,
    this.phoneNumber,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);
}
