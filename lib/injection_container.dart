import 'package:get_it/get_it.dart';
import 'package:calendar/data/datasources/database_helper.dart';
import 'package:calendar/data/datasources/local_data_source.dart';
import 'package:calendar/data/repositories/event_repository_impl.dart';
import 'package:calendar/domain/repositories/event_repository.dart';
import 'package:calendar/domain/usecases/event_usecases.dart';
import 'package:calendar/presentation/bloc/calendar_cubit.dart';
import 'package:calendar/presentation/bloc/event_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerFactory(() => EventBloc(
        getEventsForMonth: sl(),
        getEventsForDate: sl(),
        addEvent: sl(),
        updateEvent: sl(),
        deleteEvent: sl(),
      ));
  sl.registerFactory(() => CalendarCubit());

  sl.registerLazySingleton(() => GetEventsForMonth(sl()));
  sl.registerLazySingleton(() => GetEventsForDate(sl()));
  sl.registerLazySingleton(() => AddEvent(sl()));
  sl.registerLazySingleton(() => UpdateEvent(sl()));
  sl.registerLazySingleton(() => DeleteEvent(sl()));

  sl.registerLazySingleton<EventRepository>(
      () => EventRepositoryImpl(sl()));

  sl.registerLazySingleton<LocalDataSource>(
      () => LocalDataSourceImpl(sl()));

  sl.registerLazySingleton(() => DatabaseHelper.instance);
}
