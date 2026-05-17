import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/inovasi_repository.dart';
import 'data/repositories/user_repository.dart';
import 'logic/auth/auth_bloc.dart';
import 'logic/inovasi/inovasi_bloc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Inisialisasi semua repository
    final authRepo = AuthRepository();
    final inovasiRepo = InovasiRepository();
    final userRepo = UserRepository();

    // Inisialisasi AuthBloc di sini agar bisa dipakai oleh router
    final authBloc = AuthBloc(authRepo);

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authBloc),
        BlocProvider(create: (_) => InovasiBloc(inovasiRepo)),
        // Tambahkan BLoC lain di sini seiring kebutuhan
      ],
      child: Builder(
        builder: (context) {
          return MaterialApp.router(
            title: 'Karang Taruna',
            theme: AppTheme.lightTheme,
            debugShowCheckedModeBanner: false,
            routerConfig: AppRouter.router(authBloc),
          );
        },
      ),
    );
  }
}