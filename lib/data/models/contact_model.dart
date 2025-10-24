import 'package:json_annotation/json_annotation.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/contact.dart';

part 'contact_model.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class ContactModel extends Contact {
  @HiveField(0)
  @override
  final String id;

  @HiveField(1)
  @override
  final String fullName;

  @HiveField(2)
  @override
  final String phoneNumber;

  @HiveField(3)
  @override
  final String? email;

  @HiveField(4)
  @override
  final String? address;

  @HiveField(5)
  @override
  final String? profileImage;

  const ContactModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.email,
    this.address,
    this.profileImage,
  }) : super(
          id: id,
          fullName: fullName,
          phoneNumber: phoneNumber,
          email: email,
          address: address,
          profileImage: profileImage,
        );

  factory ContactModel.fromJson(Map<String, dynamic> json) =>
      _$ContactModelFromJson(json);

  Map<String, dynamic> toJson() => _$ContactModelToJson(this);

  factory ContactModel.fromEntity(Contact contact) {
    return ContactModel(
      id: contact.id,
      fullName: contact.fullName,
      phoneNumber: contact.phoneNumber,
      email: contact.email,
      address: contact.address,
      profileImage: contact.profileImage,
    );
  }
}
