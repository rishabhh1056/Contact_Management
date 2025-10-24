import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class GetAllContacts {
  final ContactRepository repository;

  GetAllContacts(this.repository);

  Future<Either<Failure, List<Contact>>> call() async {
    return await repository.getAllContacts();
  }
}

