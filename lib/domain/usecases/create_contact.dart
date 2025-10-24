import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class CreateContact {
  final ContactRepository repository;

  CreateContact(this.repository);

  Future<Either<Failure, Contact>> call(Contact contact) async {
    return await repository.createContact(contact);
  }
}

