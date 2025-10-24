import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/contact.dart';

abstract class ContactRepository {
  Future<Either<Failure, List<Contact>>> getAllContacts();
  Future<Either<Failure, List<Contact>>> searchContacts(String query);
  Future<Either<Failure, Contact>> getContactById(String id);
  Future<Either<Failure, Contact>> createContact(Contact contact);
  Future<Either<Failure, Contact>> updateContact(Contact contact);
  Future<Either<Failure, void>> deleteContact(String id);
}

