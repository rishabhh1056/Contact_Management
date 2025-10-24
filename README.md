# 📱 Contacts Management App

> A modern, offline-first contact management application built with Flutter using Clean Architecture and BLoC pattern, featuring device contact synchronization.

![Flutter](https://img.shields.io/badge/Flutter-3.8.1-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)
![Architecture](https://img.shields.io/badge/Architecture-Clean-brightgreen)
![State Management](https://img.shields.io/badge/State-BLoC-blue)
![Status](https://img.shields.io/badge/Status-Production%20Ready-success)

---

## 📑 Table of Contents

- [Features](#-features)
- [Architecture](#-architecture)
- [Project Structure](#-project-structure)
- [Technology Stack](#-technology-stack)
- [Data Flow](#-data-flow)
- [File Documentation](#-file-documentation)
- [Setup & Installation](#-setup--installation)
- [Key Concepts](#-key-concepts)
- [Screenshots](#-screenshots)

---

## ✨ Features

### Core Features
- ✅ **Offline-First Architecture** - All data stored locally using Hive database
- ✅ **Device Contact Sync** - Seamlessly sync with phone's native contacts
- ✅ **Create, Read, Update, Delete** - Full CRUD operations
- ✅ **Real-time Search** - Debounced search with 500ms delay
- ✅ **Profile Images** - Pick and store contact photos locally
- ✅ **Modern UI/UX** - Material Design 3 with smooth animations
- ✅ **Responsive Design** - Adapts to phones and tablets
- ✅ **Permission Handling** - Smart contact permission requests
- ✅ **Data Persistence** - Hive for fast local storage

### Technical Features
- ✅ **Clean Architecture** - Separation of concerns
- ✅ **BLoC Pattern** - Predictable state management
- ✅ **Dependency Injection** - GetIt for IoC
- ✅ **Error Handling** - Comprehensive failure handling
- ✅ **Code Generation** - Hive adapters and JSON serialization
- ✅ **Type Safety** - Functional programming with Dartz (Either)

---

## 🏗️ Architecture

This project follows **Clean Architecture** principles with three distinct layers:

```
┌─────────────────────────────────────────────────────────────┐
│                     PRESENTATION LAYER                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Screens    │  │     BLoC     │  │   Widgets    │      │
│  │  - List      │  │  - Events    │  │  - ListItem  │      │
│  │  - Details   │  │  - States    │  │  - Empty     │      │
│  │  - Form      │  │  - Logic     │  │  - Error     │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                            ↕
┌─────────────────────────────────────────────────────────────┐
│                      DOMAIN LAYER                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Entities   │  │  Repository  │  │  Use Cases   │      │
│  │  - Contact   │  │  Interface   │  │  - GetAll    │      │
│  │              │  │              │  │  - Create    │      │
│  │              │  │              │  │  - Update    │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                            ↕
┌─────────────────────────────────────────────────────────────┐
│                       DATA LAYER                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │    Models    │  │ Data Sources │  │  Repository  │      │
│  │ - ContactMdl │  │  - Local DB  │  │ Implementation│      │
│  │              │  │  - Device    │  │              │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

### Layer Responsibilities

#### 1️⃣ **Presentation Layer** (`lib/presentation/`)
- **Purpose**: User Interface and User Interaction
- **Components**:
  - **Screens**: UI pages (List, Details, Form, Splash)
  - **BLoC**: Business logic and state management
  - **Widgets**: Reusable UI components
- **Dependencies**: Only depends on Domain layer
- **Rule**: Never directly accesses Data layer

#### 2️⃣ **Domain Layer** (`lib/domain/`)
- **Purpose**: Business logic and rules (Pure Dart, no Flutter)
- **Components**:
  - **Entities**: Core business models (Contact)
  - **Repositories**: Abstract interfaces (contracts)
  - **Use Cases**: Single-responsibility business operations
- **Dependencies**: No dependencies on other layers
- **Rule**: Framework-independent, testable

#### 3️⃣ **Data Layer** (`lib/data/`)
- **Purpose**: Data handling and external sources
- **Components**:
  - **Models**: Data transfer objects with serialization
  - **Data Sources**: Local (Hive) and Device (flutter_contacts)
  - **Repository Impl**: Concrete implementation of domain contracts
- **Dependencies**: Implements Domain layer interfaces
- **Rule**: All external dependencies stay here

---

## 📂 Project Structure

```
contacts_management/
│
├── lib/
│   ├── core/                          # Core utilities and shared code
│   │   ├── error/
│   │   │   ├── exceptions.dart        # Custom exceptions (Cache, Server, Network)
│   │   │   └── failures.dart          # Failure classes for error handling
│   │   └── utils/
│   │       └── debouncer.dart         # Search debouncing utility
│   │
│   ├── data/                          # DATA LAYER
│   │   ├── datasources/
│   │   │   ├── contact_local_data_source.dart        # Hive local storage
│   │   │   └── device_contacts_data_source.dart      # Phone contacts sync
│   │   ├── models/
│   │   │   ├── contact_model.dart                    # Data model + JSON
│   │   │   └── contact_model.g.dart                  # Generated Hive adapter
│   │   └── repositories/
│   │       └── contact_repository_impl.dart          # Repository implementation
│   │
│   ├── domain/                        # DOMAIN LAYER
│   │   ├── entities/
│   │   │   └── contact.dart                          # Core business entity
│   │   ├── repositories/
│   │   │   └── contact_repository.dart               # Repository contract
│   │   └── usecases/
│   │       ├── get_all_contacts.dart                 # Fetch all contacts
│   │       ├── search_contacts.dart                  # Search functionality
│   │       ├── get_contact_by_id.dart               # Fetch single contact
│   │       ├── create_contact.dart                   # Add new contact
│   │       ├── update_contact.dart                   # Edit contact
│   │       └── delete_contact.dart                   # Remove contact
│   │
│   ├── presentation/                  # PRESENTATION LAYER
│   │   ├── bloc/
│   │   │   ├── contact_bloc.dart                     # Main BLoC logic
│   │   │   ├── contact_event.dart                    # User actions/events
│   │   │   └── contact_state.dart                    # UI states
│   │   ├── screens/
│   │   │   ├── splash_screen.dart                    # App splash screen
│   │   │   ├── contacts_list_screen.dart            # Main contacts list
│   │   │   ├── contact_details_screen.dart          # Contact details view
│   │   │   └── contact_form_screen.dart             # Add/Edit form
│   │   └── widgets/
│   │       ├── contact_list_item.dart               # List item component
│   │       ├── empty_state_widget.dart              # Empty state UI
│   │       └── error_widget.dart                     # Error display
│   │
│   ├── injection_container.dart       # Dependency Injection setup (GetIt)
│   └── main.dart                      # App entry point
│
├── android/                           # Android-specific configuration
├── ios/                               # iOS-specific configuration
├── test/                              # Unit and widget tests
├── pubspec.yaml                       # Dependencies and metadata
├── analysis_options.yaml              # Linting rules
└── README.md                          # This file
```

---

## 🛠️ Technology Stack

### Core Framework
| Technology | Version | Purpose |
|------------|---------|---------|
| **Flutter** | 3.8.1+ | Cross-platform UI framework |
| **Dart** | 3.0+ | Programming language |

### State Management
| Package | Version | Purpose |
|---------|---------|---------|
| **flutter_bloc** | ^8.1.6 | BLoC pattern implementation |
| **equatable** | ^2.0.5 | Value equality for states/events |

### Local Storage
| Package | Version | Purpose |
|---------|---------|---------|
| **hive** | ^2.2.3 | Fast NoSQL database |
| **hive_flutter** | ^1.1.0 | Hive Flutter integration |
| **path_provider** | ^2.1.4 | File system paths |

### Device Integration
| Package | Version | Purpose |
|---------|---------|---------|
| **flutter_contacts** | ^1.1.9 | Native contacts access |
| **permission_handler** | ^11.3.1 | Runtime permissions |
| **image_picker** | ^1.1.2 | Camera/gallery access |

### Architecture & Utilities
| Package | Version | Purpose |
|---------|---------|---------|
| **get_it** | ^7.7.0 | Dependency injection |
| **dartz** | ^0.10.1 | Functional programming (Either) |
| **uuid** | ^4.5.1 | Unique ID generation |
| **intl** | ^0.19.0 | Date formatting |

### Code Generation
| Package | Version | Purpose |
|---------|---------|---------|
| **build_runner** | ^2.4.13 | Code generation runner |
| **hive_generator** | ^2.0.1 | Hive adapter generation |
| **json_serializable** | ^6.8.0 | JSON serialization |

---

## 🔄 Data Flow

### Complete Request-Response Flow

```
┌────────────────────────────────────────────────────────────────┐
│                         USER ACTION                             │
│              (Tap button, enter text, etc.)                     │
└────────────────────────────────────────────────────────────────┘
                              ↓
┌────────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                           │
│  Screen → Dispatches Event to BLoC                             │
│  Example: context.read<ContactBloc>().add(LoadContactsEvent())  │
└────────────────────────────────────────────────────────────────┘
                              ↓
┌────────────────────────────────────────────────────────────────┐
│                      BLOC (Business Logic)                      │
│  1. Receives Event                                              │
│  2. Calls appropriate Use Case                                  │
│  3. Emits Loading State                                         │
└────────────────────────────────────────────────────────────────┘
                              ↓
┌────────────────────────────────────────────────────────────────┐
│                       USE CASE (Domain)                         │
│  Single responsibility operation                                │
│  Calls Repository interface                                     │
└────────────────────────────────────────────────────────────────┘
                              ↓
┌────────────────────────────────────────────────────────────────┐
│                  REPOSITORY IMPLEMENTATION                      │
│  1. Tries Device Contacts (if applicable)                      │
│  2. Syncs with Local Database                                   │
│  3. Handles errors with try-catch                              │
│  4. Returns Either<Failure, Data>                              │
└────────────────────────────────────────────────────────────────┘
                              ↓
┌────────────────────────────────────────────────────────────────┐
│                     DATA SOURCES                                │
│  Local: Hive Box operations (get, put, delete)                 │
│  Device: flutter_contacts API calls                            │
└────────────────────────────────────────────────────────────────┘
                              ↓
┌────────────────────────────────────────────────────────────────┐
│                    BLOC (Result Handling)                       │
│  result.fold(                                                   │
│    (failure) => emit(ErrorState),                              │
│    (data) => emit(SuccessState)                                │
│  )                                                              │
└────────────────────────────────────────────────────────────────┘
                              ↓
┌────────────────────────────────────────────────────────────────┐
│                         UI UPDATE                               │
│  BlocBuilder/BlocListener rebuilds UI based on new state        │
└────────────────────────────────────────────────────────────────┘
```

### Example: Creating a Contact

```dart
// 1. USER ACTION (UI)
onPressed: () {
  context.read<ContactBloc>().add(
    CreateContactEvent(newContact)
  );
}

// 2. BLOC receives event
void _onCreateContact(CreateContactEvent event, Emitter emit) async {
  emit(ContactLoading());
  final result = await createContact(event.contact);  // Calls Use Case
  result.fold(
    (failure) => emit(ContactError(failure.message)),
    (contact) => emit(ContactOperationSuccess('Contact created')),
  );
}

// 3. USE CASE
class CreateContact {
  Future<Either<Failure, Contact>> call(Contact contact) {
    return repository.createContact(contact);
  }
}

// 4. REPOSITORY
Future<Either<Failure, Contact>> createContact(Contact contact) async {
  try {
    final model = ContactModel.fromEntity(contact);
    await localDataSource.addContact(model);        // Save to Hive
    await deviceDataSource.addContactToDevice(model); // Sync to phone
    return Right(model);
  } on CacheException catch (e) {
    return Left(CacheFailure(e.message));
  }
}

// 5. DATA SOURCE (Hive)
Future<void> addContact(ContactModel contact) async {
  final box = Hive.box<ContactModel>('contacts');
  await box.put(contact.id, contact);
}
```

---

## 📄 File Documentation

### Core Layer Files

#### `lib/core/error/exceptions.dart`
**Purpose**: Custom exception classes for different error types.
```dart
- ServerException: API/server-related errors
- CacheException: Local storage errors
- NetworkException: Connectivity errors
```

#### `lib/core/error/failures.dart`
**Purpose**: Immutable failure classes returned to presentation layer.
```dart
- ServerFailure, CacheFailure, NetworkFailure, ValidationFailure
- All extend abstract Failure class
- Used with Either<Failure, Data> pattern
```

#### `lib/core/utils/debouncer.dart`
**Purpose**: Debounces rapid function calls (search optimization).
- Prevents excessive search queries
- 500ms delay by default
- Cancels previous timer on new input

---

### Domain Layer Files

#### `lib/domain/entities/contact.dart`
**Purpose**: Pure Dart business entity representing a contact.
```dart
class Contact extends Equatable {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String? email;
  final String? address;
  final String? profileImage;
}
```
- No dependencies on Flutter or external packages (except Equatable)
- Immutable with const constructor
- Value equality via Equatable

#### `lib/domain/repositories/contact_repository.dart`
**Purpose**: Abstract contract for data operations (interface).
```dart
abstract class ContactRepository {
  Future<Either<Failure, List<Contact>>> getAllContacts();
  Future<Either<Failure, Contact>> createContact(Contact contact);
  // ... other methods
}
```
- Defines what operations are possible
- Returns Either<Failure, Data> for error handling
- Implemented by data layer

#### `lib/domain/usecases/*.dart`
**Purpose**: Single-responsibility business operations.

**GetAllContacts**: Retrieves all contacts from repository
**SearchContacts**: Searches contacts by query string
**GetContactById**: Fetches single contact by ID
**CreateContact**: Adds new contact
**UpdateContact**: Modifies existing contact
**DeleteContact**: Removes contact

All follow this pattern:
```dart
class UseCaseName {
  final ContactRepository repository;
  
  UseCaseName(this.repository);
  
  Future<Either<Failure, ReturnType>> call(Params params) {
    return repository.someMethod(params);
  }
}
```

---

### Data Layer Files

#### `lib/data/models/contact_model.dart`
**Purpose**: Data transfer object with serialization capabilities.
```dart
@HiveType(typeId: 0)
@JsonSerializable()
class ContactModel extends Contact {
  // Hive field annotations
  @HiveField(0) final String id;
  @HiveField(1) final String fullName;
  // ...
  
  // JSON serialization
  factory ContactModel.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  
  // Entity conversion
  factory ContactModel.fromEntity(Contact contact);
}
```
- Extends domain Contact entity
- Hive annotations for database storage
- JSON serialization for potential API use
- Conversion methods between entity and model

#### `lib/data/datasources/contact_local_data_source.dart`
**Purpose**: Hive database operations (local storage).

**Interface**:
```dart
abstract class ContactLocalDataSource {
  Future<List<ContactModel>> getAllContacts();
  Future<ContactModel?> getContactById(String id);
  Future<void> addContact(ContactModel contact);
  Future<void> updateContact(ContactModel contact);
  Future<void> deleteContact(String id);
  Future<List<ContactModel>> searchContacts(String query);
}
```

**Implementation**:
- Uses Hive box named 'contacts'
- CRUD operations on ContactModel
- Search filters by name, phone, email, address
- Throws CacheException on errors

#### `lib/data/datasources/device_contacts_data_source.dart`
**Purpose**: Native phone contacts integration.

**Features**:
- Requests contacts permission
- Fetches device contacts with flutter_contacts
- Adds new contacts to device
- Updates existing device contacts
- Deletes contacts from device
- Converts between flutter_contacts.Contact and ContactModel

**Permission Flow**:
```dart
1. Check permission status
2. Request if not granted
3. Throw exception if denied
4. Proceed with operation
```

#### `lib/data/repositories/contact_repository_impl.dart`
**Purpose**: Concrete implementation of repository contract.

**Strategy**:
1. **Sync on getAllContacts**:
   - Fetch from device contacts
   - Merge into local Hive database
   - Return local data
   
2. **Dual Write on Create/Update/Delete**:
   - Write to local database (primary)
   - Sync to device contacts (best effort)
   - Continue even if device sync fails

3. **Error Handling**:
   - Catches exceptions from data sources
   - Converts to Failure objects
   - Returns Either<Failure, Data>

---

### Presentation Layer Files

#### `lib/presentation/bloc/contact_event.dart`
**Purpose**: User actions that trigger state changes.

**Events**:
- `LoadContactsEvent`: Initial load
- `SearchContactsEvent(query)`: Search contacts
- `RefreshContactsEvent`: Pull-to-refresh
- `LoadContactDetailsEvent(id)`: View details
- `CreateContactEvent(contact)`: Add new
- `UpdateContactEvent(contact)`: Edit existing
- `DeleteContactEvent(id)`: Remove contact

#### `lib/presentation/bloc/contact_state.dart`
**Purpose**: UI states representing different scenarios.

**States**:
- `ContactInitial`: Starting state
- `ContactLoading`: Operation in progress
- `ContactsLoaded(contacts)`: List loaded
- `ContactDetailsLoaded(contact)`: Single contact
- `ContactOperationSuccess(message)`: Success feedback
- `ContactError(message)`: Error display
- `ContactSearching`: Search in progress
- `ContactSearchResults(contacts, query)`: Search complete

#### `lib/presentation/bloc/contact_bloc.dart`
**Purpose**: Business logic controller connecting UI to domain.

**Responsibilities**:
- Receives events from UI
- Calls appropriate use cases
- Emits states based on results
- Manages loading states
- Handles errors

**Event Handlers**:
```dart
on<LoadContactsEvent>(_onLoadContacts);
on<SearchContactsEvent>(_onSearchContacts);
on<CreateContactEvent>(_onCreateContact);
on<UpdateContactEvent>(_onUpdateContact);
on<DeleteContactEvent>(_onDeleteContact);
```

#### `lib/presentation/screens/splash_screen.dart`
**Purpose**: App launch screen with animations.

**Features**:
- Animated logo with scale effect
- Gradient background matching theme
- 2-second delay before navigation
- Smooth transitions

#### `lib/presentation/screens/contacts_list_screen.dart`
**Purpose**: Main screen displaying all contacts.

**Features**:
- **Custom AppBar**: Gradient with contact count
- **Search Bar**: Debounced real-time search
- **Pull-to-Refresh**: Reload contacts
- **Empty State**: Helpful message when no contacts
- **Floating Action Button**: Add new contact
- **Responsive**: Adapts to phone/tablet
- **Animations**: Smooth transitions and effects

**UI Components**:
- SliverAppBar with gradient
- Search field with debouncing
- ListView with ContactListItem widgets
- FAB for adding contacts

#### `lib/presentation/screens/contact_details_screen.dart`
**Purpose**: Detailed view of a single contact.

**Features**:
- Large profile image with Hero animation
- Contact information cards
- Edit and Delete actions
- Delete confirmation dialog
- Smooth scroll animations
- Call/Email/SMS quick actions

#### `lib/presentation/screens/contact_form_screen.dart`
**Purpose**: Create/Edit contact form.

**Features**:
- **Modes**: Create new or edit existing
- **Image Picker**: Camera or gallery selection
- **Form Validation**: Required fields
- **Responsive Layout**: Phone and tablet
- **Smooth Animations**: Slide-in effects
- **Auto-save**: Saves to local and device

**Form Fields**:
- Profile image (optional)
- Full name (required)
- Phone number (required)
- Email (optional)
- Address (optional)

#### `lib/presentation/widgets/contact_list_item.dart`
**Purpose**: Reusable contact card component.

**Features**:
- Profile avatar with gradient fallback
- Name and phone display
- Tap animation with scale effect
- Hero animation for details transition
- Card design with shadow
- Responsive sizing

#### `lib/presentation/widgets/empty_state_widget.dart`
**Purpose**: Displays when no contacts exist.

**Features**:
- Large icon
- Primary message
- Optional subtitle
- Customizable content

#### `lib/presentation/widgets/error_widget.dart`
**Purpose**: Error display component.

**Features**:
- Error icon
- Error message
- Retry button
- Clean design

---

### Configuration Files

#### `lib/injection_container.dart`
**Purpose**: Dependency injection setup using GetIt.

**Registration Strategy**:
```dart
// Factories (new instance each time)
sl.registerFactory(() => ContactBloc(...));

// Lazy Singletons (created when first needed)
sl.registerLazySingleton(() => GetAllContacts(sl()));
sl.registerLazySingleton<ContactRepository>(() => ContactRepositoryImpl(...));
```

**Initialization**:
```dart
Future<void> init() async {
  await Hive.initFlutter();
  Hive.registerAdapter(ContactModelAdapter());
  await Hive.openBox<ContactModel>('contacts');
  
  // Register all dependencies
}
```

#### `lib/main.dart`
**Purpose**: Application entry point.

**Flow**:
1. Initialize Flutter bindings
2. Initialize dependency injection
3. Create BlocProvider for ContactBloc
4. Setup MaterialApp with theme
5. Define routes (splash → home)

---

## 🚀 Setup & Installation

### Prerequisites
- Flutter SDK 3.8.1 or higher
- Dart 3.0 or higher
- Android Studio / VS Code
- Physical device or emulator

### Installation Steps

1. **Clone the repository**
```bash
git clone <repository-url>
cd contacts_management
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate code**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Run the app**
```bash
flutter run
```

### Android Setup

Add permissions to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.READ_CONTACTS"/>
<uses-permission android:name="android.permission.WRITE_CONTACTS"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
```

### iOS Setup

Add to `ios/Runner/Info.plist`:
```xml
<key>NSContactsUsageDescription</key>
<string>This app needs access to contacts</string>
<key>NSCameraUsageDescription</key>
<string>This app needs access to camera</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs access to photo library</string>
```

---

## 🔑 Key Concepts

### 1. Clean Architecture Benefits
- **Testability**: Each layer can be tested independently
- **Maintainability**: Changes in one layer don't affect others
- **Scalability**: Easy to add new features
- **Flexibility**: Can swap implementations (e.g., Hive → SQLite)

### 2. BLoC Pattern
- **Separation**: UI separated from business logic
- **Reactive**: Stream-based state management
- **Predictable**: State changes are traceable
- **Testable**: Logic can be unit tested

### 3. Either Pattern (Dartz)
```dart
// Instead of throwing exceptions
Future<Either<Failure, Contact>> getContact(String id) async {
  try {
    final contact = await dataSource.get(id);
    return Right(contact);  // Success
  } catch (e) {
    return Left(CacheFailure(e.toString()));  // Failure
  }
}

// Usage
final result = await getContact('123');
result.fold(
  (failure) => showError(failure.message),
  (contact) => showContact(contact),
);
```

### 4. Dependency Injection
- **Inversion of Control**: Dependencies injected, not created
- **Loose Coupling**: Classes depend on abstractions
- **Easy Testing**: Can inject mocks/fakes

### 5. Repository Pattern
- **Abstraction**: Hides data source complexity
- **Single Source of Truth**: Centralizes data operations
- **Caching Strategy**: Manages local and remote data

---

## 👨‍💻 Developer

**Project**: Contacts Management App  
**Architecture**: Clean Architecture + BLoC  
**Date**: October 2025  
**Status**: Production Ready ✅

---

## 📞 Support

For issues or questions:
1. Check the documentation above
2. Review the code comments

---

**Built with ❤️ using Flutter & Clean Architecture**

