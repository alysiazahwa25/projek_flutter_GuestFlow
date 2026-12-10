import 'package:go_router/go_router.dart';
import 'admin_page.dart';
import 'auth_service.dart';
import 'check_in_page.dart';
import 'host_page.dart';
import 'landing_page.dart';
import 'login_page.dart';
import 'staff_page.dart';
import 'ticket_page.dart';

GoRouter buildRouter() => GoRouter(
      refreshListenable: authService,
      redirect: (context, state) {
        final path = state.uri.path;
        final p = authService.profile;
        final adminArea = path.startsWith('/admin');
        final hostArea = path.startsWith('/host');

        if ((adminArea || hostArea) && p == null) return '/login';
        if (adminArea && !p!.isAdmin) return '/host';
        if (hostArea && p!.isAdmin) return '/admin';
        if (path == '/login' && p != null) return p.isAdmin ? '/admin' : '/host';
        return null;
      },
      errorBuilder: (context, state) => const LandingPage(),
      routes: [
        GoRoute(path: '/', builder: (_, _) => const LandingPage()),
        GoRoute(path: '/check-in', builder: (_, _) => const CheckInPage()),
        GoRoute(
          path: '/ticket/:id',
          builder: (_, state) => TicketPage(visitId: state.pathParameters['id']!),
        ),
        GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
        GoRoute(
          path: '/admin',
          builder: (_, _) => const AdminPage(),
          routes: [GoRoute(path: 'staff', builder: (_, _) => const StaffPage())],
        ),
        GoRoute(path: '/host', builder: (_, _) => const HostPage()),
      ],
    );
