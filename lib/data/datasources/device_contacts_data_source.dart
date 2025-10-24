import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/error/exceptions.dart';
import '../models/contact_model.dart';
import 'package:uuid/uuid.dart';

abstract class DeviceContactsDataSource {
  Future<List<ContactModel>> getDeviceContacts();
  Future<void> addContactToDevice(ContactModel contact);
  Future<void> updateContactOnDevice(ContactModel contact);
  Future<void> deleteContactFromDevice(String id);
  Future<bool> checkPermission();
  Future<bool> requestPermission();
}

class DeviceContactsDataSourceImpl implements DeviceContactsDataSource {
  final Uuid uuid = const Uuid();

  @override
  Future<bool> checkPermission() async {
    return await FlutterContacts.requestPermission();
  }

  @override
  Future<bool> requestPermission() async {
    return await FlutterContacts.requestPermission();
  }

  @override
  Future<List<ContactModel>> getDeviceContacts() async {
    try {
      final hasPermission = await checkPermission();
      if (!hasPermission) {
        throw const CacheException('Contacts permission denied');
      }

      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );

      return contacts.map((contact) {
        // Get the first phone number if available
        final phoneNumber = contact.phones.isNotEmpty
            ? contact.phones.first.number
            : '';

        // Get the first email if available
        final email = contact.emails.isNotEmpty
            ? contact.emails.first.address
            : null;

        // Get address if available
        final address = contact.addresses.isNotEmpty
            ? _formatAddress(contact.addresses.first)
            : null;

        return ContactModel(
          id: contact.id,
          fullName: contact.displayName,
          phoneNumber: phoneNumber,
          email: email,
          address: address,
          profileImage: null,
        );
      }).where((contact) => contact.phoneNumber.isNotEmpty).toList();
    } catch (e) {
      throw CacheException('Failed to fetch device contacts: $e');
    }
  }

  @override
  Future<void> addContactToDevice(ContactModel contact) async {
    try {
      final hasPermission = await checkPermission();
      if (!hasPermission) {
        throw const CacheException('Contacts permission denied');
      }

      final newContact = Contact()
        ..name.first = contact.fullName.split(' ').first
        ..name.last = contact.fullName.split(' ').length > 1
            ? contact.fullName.split(' ').sublist(1).join(' ')
            : ''
        ..phones = [Phone(contact.phoneNumber)]
        ..emails = contact.email != null ? [Email(contact.email!)] : []
        ..addresses = contact.address != null
            ? [Address(contact.address!)]
            : [];

      await newContact.insert();
    } catch (e) {
      throw CacheException('Failed to add contact to device: $e');
    }
  }

  @override
  Future<void> updateContactOnDevice(ContactModel contact) async {
    try {
      final hasPermission = await checkPermission();
      if (!hasPermission) {
        throw const CacheException('Contacts permission denied');
      }

      // Get the contact to update
      final deviceContact = await FlutterContacts.getContact(contact.id);

      if (deviceContact == null) {
        throw const CacheException('Contact not found on device');
      }

      // Update the contact fields
      deviceContact.name.first = contact.fullName.split(' ').first;
      deviceContact.name.last = contact.fullName.split(' ').length > 1
          ? contact.fullName.split(' ').sublist(1).join(' ')
          : '';
      deviceContact.phones = [Phone(contact.phoneNumber)];
      deviceContact.emails = contact.email != null ? [Email(contact.email!)] : [];
      deviceContact.addresses = contact.address != null
          ? [Address(contact.address!)]
          : [];

      await deviceContact.update();
    } catch (e) {
      throw CacheException('Failed to update contact on device: $e');
    }
  }

  @override
  Future<void> deleteContactFromDevice(String id) async {
    try {
      final hasPermission = await checkPermission();
      if (!hasPermission) {
        throw const CacheException('Contacts permission denied');
      }

      // Get the contact to delete
      final deviceContact = await FlutterContacts.getContact(id);

      if (deviceContact == null) {
        throw const CacheException('Contact not found on device');
      }

      await deviceContact.delete();
    } catch (e) {
      throw CacheException('Failed to delete contact from device: $e');
    }
  }

  String _formatAddress(Address address) {
    final parts = <String>[];
    if (address.street.isNotEmpty) parts.add(address.street);
    if (address.city.isNotEmpty) parts.add(address.city);
    // if (address.region.isNotEmpty) parts.add(address.region);
    if (address.postalCode.isNotEmpty) parts.add(address.postalCode);
    if (address.country.isNotEmpty) parts.add(address.country);
    return parts.join(', ');
  }
}
