import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:calendar/presentation/bloc/calendar_cubit.dart';
import 'package:calendar/presentation/bloc/event_bloc.dart';
import 'package:calendar/presentation/pages/calendar_page.dart';
import 'package:calendar/injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<EventBloc>(
          create: (_) => di.sl<EventBloc>(),
        ),
        BlocProvider<CalendarCubit>(
          create: (_) => di.sl<CalendarCubit>(),
        ),
      ],
      child: MaterialApp(
        title: 'Calendar App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        ),
        home: const CalendarPage(),
      ),
    );
  }
}
