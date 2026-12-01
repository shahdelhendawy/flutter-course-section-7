import 'package:go_router/go_router.dart';

import 'auth_service.dart';
import 'fav_page.dart';
import 'home_page.dart';
import 'login_page.dart';

final router = GoRouter(
  initialLocation: "/home",
  // Runs before every navigation. Returning a path = go there instead.
  // Returning null = no change, continue normally.
  redirect: (context, state) {
    final loggedIn = AuthService.currentUser != null;
    final goingToLogin = state.matchedLocation == "/login";

    if (!loggedIn && !goingToLogin) return "/login"; // must log in first
    if (loggedIn && goingToLogin) return "/home"; // already logged in
    return null;
  },
  routes: [
    GoRoute(path: "/login", builder: (context, state) => const LoginPage()),
    GoRoute(path: "/home", builder: (context, state) => const HomePage()),
    GoRoute(path: "/fav", builder: (context, state) => const FavPage()),
  ],
);
