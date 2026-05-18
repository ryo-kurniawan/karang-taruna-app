import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart'; // Pastikan GoRouter diimport di sini
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/router/app_router.dart';
import 'data/repositories/auth_repository.dart';
import 'logic/auth/auth_bloc.dart';
import 'logic/auth/auth_event.dart';
import 'data/repositories/profile_repository.dart';
import 'logic/profile/profile_bloc.dart';
import 'data/repositories/user_repository.dart';
import 'logic/user_management/user_management_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://guchrtaxyltvvfemjbwr.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imd1Y2hydGF4eWx0dnZmZW1qYndyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkwMTExMjQsImV4cCI6MjA5NDU4NzEyNH0.l6ZT6itFwwkLYNQ8Xz1tzaVtl4S-Svbp8pkHn6MhfaQ',
  );

  runApp(const MyApp());
}

// Helper global access
final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => AuthRepository()),
        RepositoryProvider(create: (_) => ProfileRepository()),
        RepositoryProvider(create: (_) => UserRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(context.read<AuthRepository>())
              ..add(CheckSessionRequested()),
          ),
          BlocProvider(
            create: (context) => ProfileBloc(context.read<ProfileRepository>()),
          ),
          BlocProvider(
            create: (context) => UserManagementBloc(context.read<UserRepository>()),
          ),
        ],
        // Kita gunakan StatefulWidget terpisah di bawah untuk menangani lifecycle GoRouter
        child: const AppContent(),
      ),
    );
  }
}

// Widget anak khusus untuk menampung instance GoRouter secara persisten
class AppContent extends StatefulWidget {
  const AppContent({super.key});

  @override
  State<AppContent> createState() => _AppContentState();
}

class _AppContentState extends State<AppContent> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Di sini context.read<AuthBloc>() AMAN dipanggil karena AppContent 
    // berada di BAWAH MultiBlocProvider pada tree widget.
    final authBloc = context.read<AuthBloc>();
    _router = AppRouter.router(authBloc);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Karang Taruna App',
      debugShowCheckedModeBanner: false,
      routerConfig: _router, // Menggunakan instance router yang persisten
    );
  }
}