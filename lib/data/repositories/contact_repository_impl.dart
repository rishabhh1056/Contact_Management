import 'package:dartz/dartz.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/contact_local_data_source.dart';
import '../datasources/device_contacts_data_source.dart';
import '../models/contact_model.dart';

class ContactRepositoryImpl implements ContactRepository {
  final ContactLocalDataSource localDataSource;
  final DeviceContactsDataSource deviceContactsDataSource;

  ContactRepositoryImpl({
    required this.localDataSource,
    required this.deviceContactsDataSource,
  });

  @override
  Future<Either<Failure, List<Contact>>> getAllContacts() async {
    try {
      // First, try to get device contacts
      try {
        final deviceContacts = await deviceContactsDataSource.getDeviceContacts();

        // Sync device contacts to local storage
        for (var contact in deviceContacts) {
          try {
            await localDataSource.addContact(contact);
          } catch (e) {
            // Contact might already exist, try to update
            try {
              await localDataSource.updateContact(contact);
            } catch (_) {
              // Ignore if update also fails
            }
          }
        }
      } catch (e) {
        // If device contacts fail, just continue with local
        print('Device contacts sync failed: $e');
      }

      // Return all contacts from local storage
      final contacts = await localDataSource.getAllContacts();
      return Right(contacts);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Contact>>> searchContacts(String query) async {
    try {
      final contacts = await localDataSource.searchContacts(query);
      return Right(contacts);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Contact>> getContactById(String id) async {
    try {
      final contact = await localDataSource.getContactById(id);
      if (contact == null) {
        return const Left(CacheFailure('Contact not found'));
      }
      return Right(contact);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Contact>> createContact(Contact contact) async {
    try {
      final contactModel = ContactModel.fromEntity(contact);

      // Add to local storage
      await localDataSource.addContact(contactModel);

      // Add to device contacts
      try {
        await deviceContactsDataSource.addContactToDevice(contactModel);
      } catch (e) {
        print('Failed to add to device contacts: $e');
        // Continue even if device sync fails
      }

      return Right(contactModel);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Contact>> updateContact(Contact contact) async {
    try {
      final contactModel = ContactModel.fromEntity(contact);

      // Update in local storage
      await localDataSource.updateContact(contactModel);

      // Update on device
      try {
        await deviceContactsDataSource.updateContactOnDevice(contactModel);
      } catch (e) {
        print('Failed to update device contact: $e');
        // Continue even if device sync fails
      }

      return Right(contactModel);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteContact(String id) async {
    try {
      // Delete from local storage
      await localDataSource.deleteContact(id);

      // Delete from device
      try {
        await deviceContactsDataSource.deleteContactFromDevice(id);
      } catch (e) {
        print('Failed to delete from device contacts: $e');
        // Continue even if device sync fails
      }

      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
