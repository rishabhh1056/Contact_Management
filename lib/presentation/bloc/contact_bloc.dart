import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_contact.dart';
import '../../domain/usecases/delete_contact.dart';
import '../../domain/usecases/get_all_contacts.dart';
import '../../domain/usecases/get_contact_by_id.dart';
import '../../domain/usecases/search_contacts.dart';
import '../../domain/usecases/update_contact.dart';
import 'contact_event.dart';
import 'contact_state.dart';

class ContactBloc extends Bloc<ContactEvent, ContactState> {
  final GetAllContacts getAllContacts;
  final SearchContacts searchContacts;
  final GetContactById getContactById;
  final CreateContact createContact;
  final UpdateContact updateContact;
  final DeleteContact deleteContact;

  ContactBloc({
    required this.getAllContacts,
    required this.searchContacts,
    required this.getContactById,
    required this.createContact,
    required this.updateContact,
    required this.deleteContact,
  }) : super(ContactInitial()) {
    on<LoadContactsEvent>(_onLoadContacts);
    on<SearchContactsEvent>(_onSearchContacts);
    on<RefreshContactsEvent>(_onRefreshContacts);
    on<LoadContactDetailsEvent>(_onLoadContactDetails);
    on<CreateContactEvent>(_onCreateContact);
    on<UpdateContactEvent>(_onUpdateContact);
    on<DeleteContactEvent>(_onDeleteContact);
  }

  Future<void> _onLoadContacts(
    LoadContactsEvent event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactLoading());
    final result = await getAllContacts();
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (contacts) => emit(ContactsLoaded(contacts)),
    );
  }

  Future<void> _onSearchContacts(
    SearchContactsEvent event,
    Emitter<ContactState> emit,
  ) async {
    if (event.query.isEmpty) {
      add(LoadContactsEvent());
      return;
    }

    emit(ContactSearching());
    final result = await searchContacts(event.query);
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (contacts) => emit(ContactSearchResults(contacts, event.query)),
    );
  }

  Future<void> _onRefreshContacts(
    RefreshContactsEvent event,
    Emitter<ContactState> emit,
  ) async {
    final result = await getAllContacts();
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (contacts) => emit(ContactsLoaded(contacts)),
    );
  }

  Future<void> _onLoadContactDetails(
    LoadContactDetailsEvent event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactLoading());
    final result = await getContactById(event.id);
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (contact) => emit(ContactDetailsLoaded(contact)),
    );
  }

  Future<void> _onCreateContact(
    CreateContactEvent event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactLoading());
    final result = await createContact(event.contact);
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (contact) => emit(const ContactOperationSuccess('Contact created successfully')),
    );
  }

  Future<void> _onUpdateContact(
    UpdateContactEvent event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactLoading());
    final result = await updateContact(event.contact);
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (contact) => emit(const ContactOperationSuccess('Contact updated successfully')),
    );
  }

  Future<void> _onDeleteContact(
    DeleteContactEvent event,
    Emitter<ContactState> emit,
  ) async {
    emit(ContactLoading());
    final result = await deleteContact(event.id);
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (_) => emit(const ContactOperationSuccess('Contact deleted successfully')),
    );
  }
}

