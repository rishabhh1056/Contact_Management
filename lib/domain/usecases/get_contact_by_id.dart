import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class GetContactById {
  final ContactRepository repository;

  GetContactById(this.repository);

  Future<Either<Failure, Contact>> call(String id) async {
    return await repository.getContactById(id);
  }
}

