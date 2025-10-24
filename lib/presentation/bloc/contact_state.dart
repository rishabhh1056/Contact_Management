import 'package:equatable/equatable.dart';
import '../../../domain/entities/contact.dart';

abstract class ContactState extends Equatable {
  const ContactState();

  @override
  List<Object?> get props => [];
}

class ContactInitial extends ContactState {}

class ContactLoading extends ContactState {}

class ContactsLoaded extends ContactState {
  final List<Contact> contacts;

  const ContactsLoaded(this.contacts);

  @override
  List<Object> get props => [contacts];
}

class ContactDetailsLoaded extends ContactState {
  final Contact contact;

  const ContactDetailsLoaded(this.contact);

  @override
  List<Object> get props => [contact];
}

class ContactOperationSuccess extends ContactState {
  final String message;

  const ContactOperationSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class ContactError extends ContactState {
  final String message;

  const ContactError(this.message);

  @override
  List<Object> get props => [message];
}

class ContactSearching extends ContactState {}

class ContactSearchResults extends ContactState {
  final List<Contact> contacts;
  final String query;

  const ContactSearchResults(this.contacts, this.query);

  @override
  List<Object> get props => [contacts, query];
}

