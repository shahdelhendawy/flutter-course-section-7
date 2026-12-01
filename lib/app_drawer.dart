import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'auth_service.dart';

/// The side menu used by Home and Favourites.
class AppDrawer extends StatelessWidget {
  /// Called when the Favourites page is closed, so the caller can refresh.
  final VoidCallback? onFavouritesClosed;

  const AppDrawer({super.key, this.onFavouritesClosed});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                "Hi, ${AuthService.currentUser}",
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () {
              Navigator.of(context).pop(); // close the drawer
              context.go("/home");
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text("Favourites"),
            onTap: () async {
              Navigator.of(context).pop();
              await context.push("/fav"); // waits until Favourites is closed
              onFavouritesClosed?.call(); // then tell the caller
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Log out"),
            onTap: () async {
              await AuthService.logOut();
              if (!context.mounted) return;
              context.go("/login");
            },
          ),
        ],
      ),
    );
  }
}
