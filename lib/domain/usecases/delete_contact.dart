import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../repositories/contact_repository.dart';

class DeleteContact {
  final ContactRepository repository;

  DeleteContact(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.deleteContact(id);
  }
}

