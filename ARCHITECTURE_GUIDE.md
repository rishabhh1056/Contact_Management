# 🏗️ Architecture Guide - Contacts Management App

## Table of Contents
- [Architecture Overview](#architecture-overview)
- [Layer Details](#layer-details)
- [Design Patterns](#design-patterns)
- [Data Flow Diagrams](#data-flow-diagrams)
- [Best Practices](#best-practices)

---

## Architecture Overview

### Clean Architecture Layers

```
┌───────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                      │
│                  (lib/presentation/)                       │
│                                                            │
│  ┌─────────────┐  ┌──────────────┐  ┌─────────────┐     │
│  │   Screens   │  │     BLoC     │  │   Widgets   │     │
│  │             │  │              │  │             │     │
│  │ - Splash    │  │ - Events     │  │ - ListItem  │     │
│  │ - List      │  │ - States     │  │ - Empty     │     │
│  │ - Details   │  │ - Logic      │  │ - Error     │     │
│  │ - Form      │  │              │  │             │     │
│  └─────────────┘  └──────────────┘  └─────────────┘     │
│                                                            │
│  Dependencies: Domain Layer only                          │
│  Framework: Flutter (Material Design 3)                   │
└───────────────────────────────────────────────────────────┘
                            ↕
                    (Use Cases Interface)
                            ↕
┌───────────────────────────────────────────────────────────┐
│                      DOMAIN LAYER                          │
│                    (lib/domain/)                           │
│                                                            │
│  ┌─────────────┐  ┌──────────────┐  ┌─────────────┐     │
│  │  Entities   │  │ Repositories │  │  Use Cases  │     │
│  │             │  │  (Abstract)  │  │             │     │
│  │ - Contact   │  │              │  │ - GetAll    │     │
│  │             │  │ - Interface  │  │ - Create    │     │
│  │             │  │ - Contracts  │  │ - Update    │     │
│  │             │  │              │  │ - Delete    │     │
│  └─────────────┘  └──────────────┘  └─────────────┘     │
│                                                            │
│  Dependencies: None (Pure Dart)                           │
│  Framework: Independent                                   │
└───────────────────────────────────────────────────────────┘
                            ↕
                  (Repository Implementation)
                            ↕
┌───────────────────────────────────────────────────────────┐
│                       DATA LAYER                           │
│                     (lib/data/)                            │
│                                                            │
│  ┌─────────────┐  ┌──────────────┐  ┌─────────────┐     │
│  │   Models    │  │ Data Sources │  │ Repository  │     │
│  │             │  │              │  │    Impl     │     │
│  │ - ContactMdl│  │ - Local DB   │  │             │     │
│  │ - JSON      │  │   (Hive)     │  │ - Concrete  │     │
│  │ - Hive      │  │              │  │ - Logic     │     │
│  │             │  │ - Device     │  │             │     │
│  │             │  │   Contacts   │  │             │     │
│  └─────────────┘  └──────────────┘  └─────────────┘     │
│                                                            │
│  Dependencies: Domain Layer (implements interfaces)       │
│  Framework: Hive, flutter_contacts, etc.                  │
└───────────────────────────────────────────────────────────┘
```

---

## Layer Details

### 1. Presentation Layer

#### Purpose
- Handle user interactions
- Display data to the user
- Manage UI state
- Navigate between screens

#### Components

**Screens** (`lib/presentation/screens/`)
- `splash_screen.dart` - App launch with branding
- `contacts_list_screen.dart` - Main contacts list with search
- `contact_details_screen.dart` - Single contact view
- `contact_form_screen.dart` - Add/Edit form

**BLoC** (`lib/presentation/bloc/`)
- `contact_bloc.dart` - State management logic
- `contact_event.dart` - User action definitions
- `contact_state.dart` - UI state definitions

**Widgets** (`lib/presentation/widgets/`)
- `contact_list_item.dart` - Reusable contact card
- `empty_state_widget.dart` - No contacts UI
- `error_widget.dart` - Error display

#### Rules
✅ **DO**: Use BLoC for state management
✅ **DO**: Keep screens lightweight (only UI code)
✅ **DO**: Reuse widgets across screens
❌ **DON'T**: Access data sources directly
❌ **DON'T**: Put business logic in widgets
❌ **DON'T**: Import anything from data layer

---

### 2. Domain Layer

#### Purpose
- Define business entities
- Define business rules
- Define repository contracts
- Contain use cases (business operations)

#### Components

**Entities** (`lib/domain/entities/`)
```dart
// Pure Dart class representing a Contact
class Contact extends Equatable {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final String? address;
  final String? profileImage;
  
  const Contact({...});
  
  @override
  List<Object?> get props => [...];
}
```

**Repositories** (`lib/domain/repositories/`)
```dart
// Abstract interface - no implementation
abstract class ContactRepository {
  Future<Either<Failure, List<Contact>>> getAllContacts();
  Future<Either<Failure, Contact>> createContact(Contact contact);
  // ...
}
```

**Use Cases** (`lib/domain/usecases/`)
```dart
// Single responsibility - one action
class GetAllContacts {
  final ContactRepository repository;
  
  GetAllContacts(this.repository);
  
  Future<Either<Failure, List<Contact>>> call() async {
    return await repository.getAllContacts();
  }
}
```

#### Rules
✅ **DO**: Keep entities immutable
✅ **DO**: Use abstract classes for repositories
✅ **DO**: One use case = one business operation
❌ **DON'T**: Import Flutter packages
❌ **DON'T**: Import external dependencies (except dartz, equatable)
❌ **DON'T**: Contain implementation details

---

### 3. Data Layer

#### Purpose
- Implement repository contracts
- Handle data sources (local, remote, device)
- Manage caching and synchronization
- Convert between models and entities

#### Components

**Models** (`lib/data/models/`)
```dart
// Extends domain entity, adds serialization
@HiveType(typeId: 0)
@JsonSerializable()
class ContactModel extends Contact {
  @HiveField(0) final String id;
  @HiveField(1) final String fullName;
  // ...
  
  factory ContactModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  factory ContactModel.fromEntity(Contact contact);
}
```

**Data Sources** (`lib/data/datasources/`)

*Local Data Source* (Hive):
```dart
abstract class ContactLocalDataSource {
  Future<List<ContactModel>> getAllContacts();
  Future<void> addContact(ContactModel contact);
  // ...
}

class ContactLocalDataSourceImpl implements ContactLocalDataSource {
  Future<List<ContactModel>> getAllContacts() async {
    final box = Hive.box<ContactModel>('contacts');
    return box.values.toList();
  }
}
```

*Device Data Source* (Phone Contacts):
```dart
abstract class DeviceContactsDataSource {
  Future<List<ContactModel>> getDeviceContacts();
  Future<void> addContactToDevice(ContactModel contact);
  // ...
}

class DeviceContactsDataSourceImpl implements DeviceContactsDataSource {
  Future<List<ContactModel>> getDeviceContacts() async {
    // Use flutter_contacts package
  }
}
```

**Repository Implementation** (`lib/data/repositories/`)
```dart
class ContactRepositoryImpl implements ContactRepository {
  final ContactLocalDataSource localDataSource;
  final DeviceContactsDataSource deviceContactsDataSource;
  
  @override
  Future<Either<Failure, List<Contact>>> getAllContacts() async {
    try {
      // 1. Get device contacts
      final deviceContacts = await deviceContactsDataSource.getDeviceContacts();
      
      // 2. Sync to local
      for (var contact in deviceContacts) {
        await localDataSource.addContact(contact);
      }
      
      // 3. Return local contacts
      final contacts = await localDataSource.getAllContacts();
      return Right(contacts);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
```

#### Rules
✅ **DO**: Implement domain repository interfaces
✅ **DO**: Handle all data source errors
✅ **DO**: Convert exceptions to Failures
✅ **DO**: Return Either<Failure, Data>
❌ **DON'T**: Expose data source implementation details
❌ **DON'T**: Let exceptions propagate to domain

---

## Design Patterns

### 1. Repository Pattern

**Problem**: Direct data source access creates tight coupling

**Solution**: Abstract data operations behind repository interface

```dart
// Domain defines contract
abstract class ContactRepository {
  Future<Either<Failure, List<Contact>>> getAllContacts();
}

// Data implements contract
class ContactRepositoryImpl implements ContactRepository {
  final LocalDataSource local;
  final DeviceDataSource device;
  
  @override
  Future<Either<Failure, List<Contact>>> getAllContacts() {
    // Implementation can change without affecting domain
  }
}
```

**Benefits**:
- Single source of truth
- Easy to swap implementations
- Testable with mocks

---

### 2. BLoC Pattern

**Problem**: UI and business logic mixed together

**Solution**: Separate concerns with events and states

```dart
// Event: What happened
class LoadContactsEvent extends ContactEvent {}

// State: UI condition
class ContactsLoaded extends ContactState {
  final List<Contact> contacts;
}

// BLoC: Business logic
class ContactBloc extends Bloc<ContactEvent, ContactState> {
  on<LoadContactsEvent>((event, emit) async {
    emit(ContactLoading());
    final result = await getAllContacts();
    result.fold(
      (failure) => emit(ContactError(failure.message)),
      (contacts) => emit(ContactsLoaded(contacts)),
    );
  });
}

// UI reacts to states
BlocBuilder<ContactBloc, ContactState>(
  builder: (context, state) {
    if (state is ContactsLoaded) return ContactsList(state.contacts);
    if (state is ContactError) return ErrorWidget(state.message);
    return LoadingWidget();
  },
)
```

**Benefits**:
- Predictable state changes
- Easy to test business logic
- Reactive UI updates

---

### 3. Dependency Injection

**Problem**: Classes create their own dependencies (tight coupling)

**Solution**: Inject dependencies from outside

```dart
// Bad ❌
class ContactBloc {
  final repository = ContactRepositoryImpl(); // Creates its own
}

// Good ✅
class ContactBloc {
  final ContactRepository repository; // Injected
  ContactBloc({required this.repository});
}

// Setup with GetIt
sl.registerFactory(() => ContactBloc(repository: sl()));
sl.registerLazySingleton<ContactRepository>(() => ContactRepositoryImpl(...));
```

**Benefits**:
- Loose coupling
- Easy to mock for testing
- Centralized configuration

---

### 4. Either Pattern (Functional Error Handling)

**Problem**: Exceptions for control flow are unpredictable

**Solution**: Use Either<Failure, Success> for explicit error handling

```dart
// Instead of this ❌
Future<Contact> getContact(String id) async {
  try {
    return await dataSource.get(id);
  } catch (e) {
    throw Exception(e); // Caller must remember to catch
  }
}

// Do this ✅
Future<Either<Failure, Contact>> getContact(String id) async {
  try {
    final contact = await dataSource.get(id);
    return Right(contact); // Success
  } catch (e) {
    return Left(CacheFailure(e.toString())); // Failure
  }
}

// Usage - forces error handling
final result = await getContact('123');
result.fold(
  (failure) => print('Error: ${failure.message}'),
  (contact) => print('Success: ${contact.name}'),
);
```

**Benefits**:
- Explicit error handling
- Type-safe
- No hidden exceptions

---

## Data Flow Diagrams

### Create Contact Flow

```
┌─────────────────────────────────────────────────────────────┐
│ USER                                                         │
│ Taps "Save" button on form                                  │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ SCREEN (ContactFormScreen)                                   │
│ context.read<ContactBloc>().add(                            │
│   CreateContactEvent(Contact(...))                          │
│ )                                                            │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ BLOC (ContactBloc)                                           │
│ void _onCreateContact(event, emit) {                        │
│   emit(ContactLoading());                                   │
│   final result = await createContact(event.contact);        │
│   result.fold(                                              │
│     (failure) => emit(ContactError(failure.message)),       │
│     (success) => emit(ContactOperationSuccess(...))         │
│   );                                                         │
│ }                                                            │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ USE CASE (CreateContact)                                     │
│ Future<Either<Failure, Contact>> call(Contact contact) {    │
│   return repository.createContact(contact);                 │
│ }                                                            │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ REPOSITORY (ContactRepositoryImpl)                           │
│ Future<Either<Failure, Contact>> createContact(...) {       │
│   try {                                                      │
│     1. await localDataSource.addContact(model);             │
│     2. await deviceDataSource.addContactToDevice(model);    │
│     return Right(model);                                    │
│   } catch (e) {                                             │
│     return Left(CacheFailure(e.toString()));                │
│   }                                                          │
│ }                                                            │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌──────────────────────────────────┬──────────────────────────┐
│ LOCAL DATA SOURCE (Hive)         │ DEVICE DATA SOURCE       │
│                                   │                          │
│ final box = Hive.box('contacts');│ final contact = Contact()│
│ await box.put(id, model);        │ await contact.insert();  │
└──────────────────────────────────┴──────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ BLOC emits ContactOperationSuccess                           │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ UI (BlocListener)                                            │
│ Shows success message and navigates back                     │
└─────────────────────────────────────────────────────────────┘
```

---

### Search Contacts Flow

```
┌─────────────────────────────────────────────────────────────┐
│ USER types in search field                                   │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ DEBOUNCER (500ms delay)                                      │
│ Waits for user to stop typing                               │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ SCREEN dispatches event                                      │
│ context.read<ContactBloc>().add(                            │
│   SearchContactsEvent(query)                                │
│ )                                                            │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ BLOC                                                         │
│ emit(ContactSearching());                                   │
│ final result = await searchContacts(query);                 │
│ emit(ContactSearchResults(contacts, query));                │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ USE CASE → REPOSITORY → DATA SOURCE                         │
│ Filters contacts by name, phone, email, address             │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ UI rebuilds with filtered results                            │
└─────────────────────────────────────────────────────────────┘
```

---

## Best Practices

### ✅ DO

1. **Follow SOLID Principles**
   - Single Responsibility
   - Open/Closed
   - Liskov Substitution
   - Interface Segregation
   - Dependency Inversion

2. **Keep Layers Separate**
   - Presentation depends on Domain
   - Data depends on Domain
   - Domain depends on nothing

3. **Use Dependency Injection**
   - Inject dependencies via constructor
   - Register in injection_container.dart

4. **Handle Errors Properly**
   - Use Either<Failure, Data>
   - Convert exceptions at data layer
   - Display user-friendly messages

5. **Write Testable Code**
   - Use interfaces/abstract classes
   - Inject dependencies
   - Pure functions where possible

### ❌ DON'T

1. **Mix Layers**
   - Don't import data in presentation
   - Don't put UI code in domain

2. **Skip Error Handling**
   - Always handle both success and failure
   - Never let exceptions bubble up uncaught

3. **Create Dependencies Directly**
   - Don't use `new` or constructors directly
   - Always use dependency injection

4. **Put Business Logic in UI**
   - Keep widgets dumb
   - Logic belongs in BLoC/Use Cases

5. **Expose Implementation Details**
   - Hide data sources behind repositories
   - Return domain entities, not models

---

## Testing Strategy

### Unit Tests
- Test use cases in isolation
- Test BLoC event handlers
- Test repository logic
- Mock dependencies

### Widget Tests
- Test UI components
- Test user interactions
- Test state rendering
- Mock BLoC

### Integration Tests
- Test complete flows
- Test data persistence
- Test device integration

---

**Remember**: Good architecture makes code easier to understand, test, and maintain! 🚀

