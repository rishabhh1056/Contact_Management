import 'package:equatable/equatable.dart';
import '../../../domain/entities/contact.dart';

abstract class ContactEvent extends Equatable {
  const ContactEvent();

  @override
  List<Object?> get props => [];
}

class LoadContactsEvent extends ContactEvent {}

class SearchContactsEvent extends ContactEvent {
  final String query;

  const SearchContactsEvent(this.query);

  @override
  List<Object> get props => [query];
}

class RefreshContactsEvent extends ContactEvent {}

class LoadContactDetailsEvent extends ContactEvent {
  final String id;

  const LoadContactDetailsEvent(this.id);

  @override
  List<Object> get props => [id];
}

class CreateContactEvent extends ContactEvent {
  final Contact contact;

  const CreateContactEvent(this.contact);

  @override
  List<Object> get props => [contact];
}

class UpdateContactEvent extends ContactEvent {
  final Contact contact;

  const UpdateContactEvent(this.contact);

  @override
  List<Object> get props => [contact];
}

class DeleteContactEvent extends ContactEvent {
  final String id;

  const DeleteContactEvent(this.id);

  @override
  List<Object> get props => [id];
}

