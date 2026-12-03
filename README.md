# MyAnime — Section 6–7 task

MyAnime is a Flutter app using the Kitsu API. This version adds defensive JSON parsing, centralized Dio configuration, API error messages, upcoming anime, pagination, search, per-user local accounts, and per-user favourites.

## Run

```bash
flutter pub get
flutter run
```

The app uses only `dio`, `go_router`, and `shared_preferences` in addition to Flutter's standard dependencies. Accounts and passwords are stored in `shared_preferences` for this course exercise only; this is not secure authentication.

## Release build (A6)

```bash
flutter build apk
```

The starter project placed `android.permission.INTERNET` only in `android/app/src/debug/AndroidManifest.xml`. That permission is merged into Debug builds, so network requests work there. Release builds do not include the debug manifest, so the app could not access Kitsu. The permission has now been added to `android/app/src/main/AndroidManifest.xml`, which applies to Release as well. Build and launch the APK on a connected Android device to verify live API access.

## Screenshots

Add screenshots from the running app before submission:

- `screenshots/login.png` — Login / Sign up
- `screenshots/home.png` — Home and anime cards
- `screenshots/search-no-results.png` — empty search result
- `screenshots/favourites.png` — Favourites

## Part C — Spot the problem

### 1. Test 1: `context.go`

Home is removed/replaced when navigating with `go` to the other location, so returning to `/home` creates a new Home page.
The console prints `Home: initState` again, because the new State object initializes.
Home reloads the favourite IDs from storage, so its heart reflects the latest saved state.

### 2. Test 2: `context.push` and `pop`

`push` places Favourites above the existing Home route; Home remains mounted underneath it.
Removing a favourite updates storage and Favourites, but does not automatically update Home's in-memory `Set`.
When `pop` returns to Home, its old State is still there, so `initState` does not print again and the heart can remain filled.

### 3. Which screen is correct?

Favourites is correct because it reflects the latest stored IDs and its own updated list.
Home is showing an old in-memory copy of the favourite IDs until it reloads or receives an update.

### 4. A simple fix and its drawback

Home awaits the result of pushing Favourites, then reloads the saved IDs after the route is popped.
This fixes the stale heart for this navigation path, and a callback from Favourites could also notify Home directly.
The approach is manual: each route and each mutation path must remember to trigger the right reload or callback.

### 5. Would it scale to ten screens?

Not well. Each screen would need custom callbacks, reload logic, or route-result handling, creating duplicated code and missed update paths.
A shared state solution is better as the app grows, which is why state management is introduced in the next section.

## Submission recording

Record a 1–2 minute demo showing: offline error and Retry, upcoming anime with missing-field fallbacks, a search with no results, and two accounts with different favourites. Include the recording and the screenshots above in your own repository.
