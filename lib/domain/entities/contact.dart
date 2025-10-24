import 'package:equatable/equatable.dart';

class Contact extends Equatable {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final String? address;
  final String? profileImage;

  const Contact({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.email,
    this.address,
    this.profileImage,
  });

  @override
  List<Object?> get props => [
        id,
        fullName,
        phoneNumber,
        email,
        address,
        profileImage,
      ];
}

