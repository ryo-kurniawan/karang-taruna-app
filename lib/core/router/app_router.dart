import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../logic/auth/auth_bloc.dart';
import '../../logic/auth/auth_state.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/shared/profile_page.dart';
import '../../presentation/pages/shared/edit_profile_page.dart';
import '../../presentation/pages/shared/change_password_page.dart';
import '../../presentation/pages/ketua_divisi/pengajuan_inovasi_page.dart';
import '../../presentation/pages/ketua_umum/verifikasi_page.dart';
import '../../presentation/pages/ketua_umum/manajemen_user_page.dart';
import '../../presentation/widgets/main_scaffold.dart';
import '../constants/app_constants.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router(AuthBloc authBloc) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/login',
      redirect: (context, state) {
        final authState = authBloc.state;
        final location = state.matchedLocation;

        // 1. Biarkan loading selesai terlebih dahulu
        if (authState is AuthInitial || authState is AuthLoading) return null;

        final isAuthPage = location == '/login' || location == '/register';

        // 2. KONDISI LOGOUT / BELUM LOGIN (Paling Krusial)
        // Jika user tidak terautentikasi dan TIDAK sedang di halaman auth, PAKSA ke /login
        if (authState is AuthUnauthenticated) {
          return isAuthPage ? null : '/login';
        }

        // 3. KONDISI BERHASIL LOGIN
        if (authState is AuthSuccess) {
          // Jika sudah login tapi malah mengakses halaman login/register, lempar ke dashboard
          if (isAuthPage) {
            return authState.user.role == AppConstants.roleKetuaUmum
                ? '/ketua-umum/verifikasi'
                : '/ketua-divisi/pengajuan';
          }

          // Proteksi Role Mismatch (Hak Akses)
          final role = authState.user.role;
          if (location.startsWith('/ketua-umum') &&
              role != AppConstants.roleKetuaUmum) {
            return '/ketua-divisi/pengajuan';
          }
          if (location.startsWith('/ketua-divisi') &&
              role == AppConstants.roleKetuaUmum) {
            return '/ketua-umum/verifikasi';
          }
        }

        return null;
      },
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, __) => const LoginPage(),
        ),
        GoRoute(
          path: '/profile/edit',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, __) => const EditProfilePage(),
        ),
        GoRoute(
          path: '/profile/password',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, __) => const ChangePasswordPage(),
        ),

        // ── SHELL: Ketua Umum ────────────────────────────────────────────
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => MainScaffold(
            navigationShell: navigationShell,
            items: const [
              NavItem(
                icon: Icons.assignment_outlined,
                activeIcon: Icons.assignment,
                label: 'Verifikasi',
              ),
              NavItem(
                icon: Icons.people_outline,
                activeIcon: Icons.people,
                label: 'Users',
              ),
              NavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Profile',
              ),
            ],
          ),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/ketua-umum/verifikasi',
                builder: (_, __) => const VerifikasiPage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/ketua-umum/users',
                builder: (_, __) => const ManajemenUserPage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/ketua-umum/profile',
                builder: (_, __) => const ProfilePage(),
              ),
            ]),
          ],
        ),

        // ── SHELL: Ketua Divisi ──────────────────────────────────────────
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) => MainScaffold(
            navigationShell: navigationShell,
            items: const [
              NavItem(
                icon: Icons.lightbulb_outline,
                activeIcon: Icons.lightbulb,
                label: 'Pengajuan',
              ),
              NavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Profile',
              ),
            ],
          ),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/ketua-divisi/pengajuan',
                builder: (_, __) => const PengajuanInovasiPage(),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/ketua-divisi/profile',
                builder: (_, __) => const ProfilePage(),
              ),
            ]),
          ],
        ),
      ],
      errorBuilder: (_, state) => Scaffold(
        body: Center(child: Text('Halaman tidak ditemukan: ${state.error}')),
      ),
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  late final _subscription;

  GoRouterRefreshStream(Stream stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}