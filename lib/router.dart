import 'package:go_router/go_router.dart';
import 'package:myanime_1/auth_service.dart';
import 'package:myanime_1/fav_page.dart';
import 'package:myanime_1/home_page.dart';
import 'package:myanime_1/login_page.dart';

final router = GoRouter(
  initialLocation: '/home',
  refreshListenable: AuthService.instance,
  redirect: (context, state) {
    final loggedIn = AuthService.instance.isLoggedIn;
    final isLogin = state.matchedLocation == '/login';
    if (!loggedIn && !isLogin) return '/login';
    if (loggedIn && isLogin) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(path: '/fav', builder: (context, state) => const FavPage()),
  ],
);
