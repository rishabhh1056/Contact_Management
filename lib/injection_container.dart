import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/datasources/contact_local_data_source.dart';
import 'data/datasources/device_contacts_data_source.dart';
import 'data/models/contact_model.dart';
import 'data/repositories/contact_repository_impl.dart';
import 'domain/repositories/contact_repository.dart';
import 'domain/usecases/create_contact.dart';
import 'domain/usecases/delete_contact.dart';
import 'domain/usecases/get_all_contacts.dart';
import 'domain/usecases/get_contact_by_id.dart';
import 'domain/usecases/search_contacts.dart';
import 'domain/usecases/update_contact.dart';
import 'presentation/bloc/contact_bloc.dart';


final sl = GetIt.instance;

Future<void> init() async {
  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive Adapter
  Hive.registerAdapter(ContactModelAdapter());

  // Open Hive Box
  await Hive.openBox<ContactModel>(ContactLocalDataSourceImpl.boxName);

  // BLoC
  sl.registerFactory(
    () => ContactBloc(
      getAllContacts: sl(),
      searchContacts: sl(),
      getContactById: sl(),
      createContact: sl(),
      updateContact: sl(),
      deleteContact: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetAllContacts(sl()));
  sl.registerLazySingleton(() => SearchContacts(sl()));
  sl.registerLazySingleton(() => GetContactById(sl()));
  sl.registerLazySingleton(() => CreateContact(sl()));
  sl.registerLazySingleton(() => UpdateContact(sl()));
  sl.registerLazySingleton(() => DeleteContact(sl()));

  // Repository
  sl.registerLazySingleton<ContactRepository>(
    () => ContactRepositoryImpl(
      localDataSource: sl(),
      deviceContactsDataSource: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<ContactLocalDataSource>(
    () => ContactLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<DeviceContactsDataSource>(
    () => DeviceContactsDataSourceImpl(),
  );
}
