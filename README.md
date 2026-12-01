# MyAnime

A Flutter app that loads anime from the real Kitsu API.
Built on the Section 6-7 base app and upgraded with professional networking, login, search and favourites.

Packages used: dio, go_router, shared_preferences.

## How to run

    flutter pub get
    flutter run -d chrome

## What I built

**Part A: Professional networking**
- A1: null-safe `Anime.fromJson` with fallbacks ("N/A", image placeholder, "No description"). One broken anime never breaks the page.
- A2: the server's own message (`errors[0].detail`) is shown, plus clear messages for 400 and 406.
- A3: one `ApiClient` (Dio with `BaseOptions`) used by the whole app.
- A4: `fields[anime]` asks only for the fields the screen shows, and the card shows `canonicalTitle`.
- A5: 20 per page, no double requests, stops at the end (`links.next`), bottom loading indicator, SnackBar on page 2+ errors (scrolling again retries), pull to refresh.

**Part B: Features**
- B1: sign up, log in, log out with `shared_preferences` (many accounts, remembered user, `redirect` in GoRouter).
- B2: search with `filter[text]` (debounced, all pages, "No results for ...", clear brings back the full list).
- B3: favourites saved by anime ID per user, loaded in ONE request with `filter[id]`, a Drawer to move between Home and Favourites.

Note: saving passwords in `shared_preferences` is NOT safe. It is only for practice.

## Screenshots

| Login | Login error |
|---|---|
| ![Login](screenshots/login.png) | ![Login error](screenshots/login_errors.png) |

| Home | Search |
|---|---|
| ![Home](screenshots/home.png) | ![Search](screenshots/search.png) |

| No results | Favourites |
|---|---|
| ![No results](screenshots/no_results.png) | ![Favourites](screenshots/favourites.png) |

| No favourites yet | Error 400 |
|---|---|
| ![No favourites](screenshots/no_favourites.png) | ![Error 400](screenshots/error_400.png) |

| Error 406 |
|---|
| ![Error 406](screenshots/error_406.png) |

## A6: The release build

The release build did not have the INTERNET permission. In an Android app, internet access must be declared in `android/app/src/main/AndroidManifest.xml` with `<uses-permission android:name="android.permission.INTERNET"/>`. The `main` manifest of this project did not have it, so every request of the release APK is blocked.

The debug build worked without it because Flutter automatically declares INTERNET in the `debug` and `profile` manifests: the Flutter tool needs it during development to talk to the running app (hot reload, breakpoints). The release build is built from the `main` manifest only.

I added the permission to the `main` manifest, built the release APK with `flutter build apk`, installed it on a phone, and it loads the data.

## Part C: Spot the Problem

| | Home to Favourites | Back to Home | Heart on Home | Console |
|---|---|---|---|---|
| Test 1 | `context.go("/fav")` | `context.go("/home")` | Updated (empty) | `Home: initState` printed again |
| Test 2 | `context.push("/fav")` | `context.pop()` | Still filled (old) | No new `Home: initState` |

**1. Why was the heart on Home updated in Test 1? What did the console show?**
`context.go` replaces the navigation stack. When I went to Favourites, Home was removed from the stack, so a brand new Home was built when I came back. Its `initState` ran again and it read the favourites from storage again, so it saw the removal. The console printed `Home: initState` a second time, which proves the page was rebuilt from scratch.

**2. Why is the heart on Home still filled in Test 2? What did the console show?**
`context.push` puts Favourites on top of Home and keeps Home alive underneath. When I pop, Home is just revealed again with the same State and the same old copy of the favourite IDs (`_favIds`). Nothing told it that the data changed. The console showed no new `Home: initState`, because Home was never rebuilt.

**3. Which screen has the correct favourites, and which shows an old copy?**
Favourites is correct: it just changed the saved data and its list matches it. Home shows an old copy that it loaded earlier and kept in its own State variable.

**4. How can I fix Test 2 with what we know? What was hard or ugly?**
`context.push` returns a Future that completes when the page is closed. I `await` it in the drawer, and then a callback calls `_loadFavourites()` in Home to read the data again. After this, the heart on Home is updated in Test 2.
It works, but it is ugly:
- Every place that opens Favourites must remember the `await` and the callback. If one place forgets, that screen stays stale.
- I have to pass callbacks from widget to widget (Home to Drawer).
- The storage is read again every time, even when nothing changed.
- It only covers the case where Favourites is opened with `push` from this drawer.

**5. Would my fix still work if 10 screens show the favourites?**
No. Every screen would need its own callback and its own reload, and forgetting one gives a stale screen. The same data would be copied into 10 different State objects, and nobody owns it. The better design is one shared source of truth that every screen watches and that updates all of them automatically. That is what state management is for, and it is why we will need a package for it later.


## Screen recording

Video (1-2 minutes):https://drive.google.com/file/d/1jx-n3i7AObaI223d7MaffDOOFdsA5QuO/view?usp=sharing

It shows: no internet with a Retry button, upcoming anime loading with fallbacks (no crash), a search with no results, and login accounts with different favourites.
