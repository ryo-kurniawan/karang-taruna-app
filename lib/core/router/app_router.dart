import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karang_taruna_app/presentation/pages/auth/register_page.dart';
import '../../logic/auth/auth_bloc.dart';
import '../../logic/auth/auth_state.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/guest/inovasi_list_page.dart';
import '../../presentation/pages/guest/inovasi_detail_page.dart';
import '../../presentation/pages/shared/splash_page.dart';
import '../../presentation/pages/shared/profile_page.dart';
import '../../presentation/pages/ketua_divisi/pengajuan_inovasi_page.dart';
import '../../presentation/pages/ketua_umum/verifikasi_page.dart';
import '../../presentation/pages/ketua_umum/manajemen_user_page.dart';
import '../../core/constants/app_constants.dart';

class AppRouter {
  static GoRouter router(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: '/splash',
      // Redirect berdasarkan state AuthBloc
      redirect: (context, state) {
        final authState = authBloc.state;
        final isOnSplash = state.matchedLocation == '/splash';
        final isOnLogin = state.matchedLocation == '/login';

        // Masih loading → tetap di splash
        if (authState is AuthLoading || authState is AuthInitial) {
          return isOnSplash ? null : '/splash';
        }
        // Sudah login → redirect ke dashboard sesuai role
        if (authState is AuthAuthenticated) {
          if (isOnSplash || isOnLogin) {
            return authState.role == AppConstants.roleKetuaUmum
                ? '/ketua-umum/verifikasi'
                : '/ketua-divisi/pengajuan';
          }
        }
        // Belum login → ke halaman publik
        if (authState is AuthUnauthenticated) {
          if (isOnSplash) return '/inovasi';
          // Halaman protected → redirect ke login
          final isProtected = state.matchedLocation.startsWith('/ketua');
          if (isProtected) return '/login';
        }
        return null; // tidak perlu redirect
      },
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      routes: [
        GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
        GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
        GoRoute(
          path: '/register',
          builder: (_, __) => const RegisterPage(),
        ),
        GoRoute(path: '/inovasi', builder: (_, __) => const InovasiListPage()),
        GoRoute(
          path: '/inovasi/:id',
          builder: (_, state) {
            final id = int.parse(state.pathParameters['id']!);
            return InovasiDetailPage();
          },
        ),
        GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
        // Ketua Divisi routes
        GoRoute(
          path: '/ketua-divisi/pengajuan',
          builder: (_, __) => const PengajuanInovasiPage(),
        ),
        // Ketua Umum routes
        GoRoute(
          path: '/ketua-umum/verifikasi',
          builder: (_, __) => const VerifikasiPage(),
        ),
        GoRoute(
          path: '/ketua-umum/users',
          builder: (_, __) => const ManajemenUserPage(),
        ),
      ],
      errorBuilder: (_, state) => Scaffold(
        body: Center(child: Text('Halaman tidak ditemukan: ${state.error}')),
      ),
    );
  }
}

// Helper agar GoRouter bisa listen ke stream BLoC
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream stream) {
    stream.listen((_) => notifyListeners());
  }
}