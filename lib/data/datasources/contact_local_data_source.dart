import 'package:hive/hive.dart';
import '../../core/error/exceptions.dart';
import '../models/contact_model.dart';

abstract class ContactLocalDataSource {
  Future<List<ContactModel>> getAllContacts();
  Future<ContactModel?> getContactById(String id);
  Future<void> addContact(ContactModel contact);
  Future<void> updateContact(ContactModel contact);
  Future<void> deleteContact(String id);
  Future<List<ContactModel>> searchContacts(String query);
}

class ContactLocalDataSourceImpl implements ContactLocalDataSource {
  static const String boxName = 'contacts';

  ContactLocalDataSourceImpl();

  Box<ContactModel> _contactsBox() {
    if (!Hive.isBoxOpen(boxName)) {
      throw const CacheException('Contacts box is not open');
    }
    return Hive.box<ContactModel>(boxName);
  }

  @override
  Future<void> addContact(ContactModel contact) async {
    try {
      final box = _contactsBox();
      await box.put(contact.id, contact);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> deleteContact(String id) async {
    try {
      final box = _contactsBox();
      await box.delete(id);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<List<ContactModel>> getAllContacts() async {
    try {
      final box = _contactsBox();
      return box.values.toList();
    } catch (e) {
      throw const CacheException('Failed to read contacts');
    }
  }

  @override
  Future<ContactModel?> getContactById(String id) async {
    try {
      final box = _contactsBox();
      return box.get(id);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<List<ContactModel>> searchContacts(String query) async {
    try {
      final box = _contactsBox();
      final lower = query.toLowerCase();
      final results = box.values.where((c) {
        return c.fullName.toLowerCase().contains(lower) ||
            c.phoneNumber.toLowerCase().contains(lower) ||
            (c.email ?? '').toLowerCase().contains(lower) ||
            (c.address ?? '').toLowerCase().contains(lower);
      }).toList();
      return results;
    } catch (e) {
      throw CacheException(e.toString());
    }
  }

  @override
  Future<void> updateContact(ContactModel contact) async {
    try {
      final box = _contactsBox();
      if (!box.containsKey(contact.id)) {
        throw const CacheException('Contact not found');
      }
      await box.put(contact.id, contact);
    } catch (e) {
      throw CacheException(e.toString());
    }
  }
}
