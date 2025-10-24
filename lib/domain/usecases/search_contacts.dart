import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class SearchContacts {
  final ContactRepository repository;

  SearchContacts(this.repository);

  Future<Either<Failure, List<Contact>>> call(String query) async {
    return await repository.searchContacts(query);
  }
}

