import 'package:flutter_test/flutter_test.dart';
import 'package:contacts_management/domain/entities/contact.dart';

void main() {
  group('Contact Entity', () {
    test('should create a valid contact', () {
      // Arrange & Act
      const contact = Contact(
        id: '1',
        fullName: 'John Doe',
        phoneNumber: '+1234567890',
        email: 'john@example.com',
        address: '123 Main St',
      );

      // Assert
      expect(contact.id, '1');
      expect(contact.fullName, 'John Doe');
      expect(contact.phoneNumber, '+1234567890');
      expect(contact.email, 'john@example.com');
      expect(contact.address, '123 Main St');
    });

    test('contacts with same values should be equal', () {
      // Arrange
      const contact1 = Contact(
        id: '1',
        fullName: 'John Doe',
        phoneNumber: '+1234567890',
      );

      const contact2 = Contact(
        id: '1',
        fullName: 'John Doe',
        phoneNumber: '+1234567890',
      );

      // Assert
      expect(contact1, contact2);
    });
  });
}

