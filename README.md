# Posts App

A production-quality Flutter client for the [DummyJSON](https://dummyjson.com) API: username/password
authentication with persisted sessions, and a searchable, paginated posts feed with a detail view.

Built with Flutter 3.19+ / Dart 3+, following a strict layered architecture with dependency injection,
typed error handling, and unit tests targeting ≥70% coverage of business logic.

## Table of contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Technology choices](#technology-choices)
- [Why Bloc](#why-bloc)
- [Setup](#setup)
- [Environment configuration](#environment-configuration)
- [Running the app](#running-the-app)
- [Testing](#testing)
- [Authentication](#authentication)
- [Design reference](#design-reference)
- [Assumptions & known limitations](#assumptions--known-limitations)

## Overview

The app has three features:

- **Auth** — login with a DummyJSON username/password, session persistence via `shared_preferences`,
  automatic session restoration (with server-side re-validation) on app restart, and logout.
- **Posts** — a dashboard with a debounced backend search, an infinite-scroll paginated feed, a
  post detail screen, and pull-to-refresh — all against real `GET /posts` / `GET /posts/search` /
  `GET /posts/{id}` calls.
- **Profile** — reached as one of the dashboard's 5 bottom-nav tabs: avatar, name, a grouped menu
  (Settings / My Friends / My Favourite / Latest Reviews / Followers), and Log Out.

## Architecture

Strict one-way layering, enforced per feature:

```
presentation  →  domain  →  data
   (Bloc/UI)      (entities,     (models, datasources,
                   usecases,      repository impl)
                   repository
                   interfaces)
```

```
lib/
  core/
    config/       AppConfig - reads --dart-define values
    constants/     API endpoint paths
    di/            get_it composition root (setupDependencies)
    error/         Failure (domain-facing) / AppException (data-facing) + the mapper between them
    network/       DioClient - the only file that imports package:dio
    storage/       LocalStorage - the only file that imports shared_preferences
    theme/         AppColors / AppTheme (from the design reference)
    utils/         Result<T> (Ok/Err) - typed success/failure without exceptions crossing layers
    widgets/       Shared empty/error state widgets
  features/
    auth/
      data/        UserModel, AuthResponseModel, remote+local datasources, AuthRepositoryImpl
      domain/      User/AuthSession entities, AuthRepository interface, Login/Logout/RestoreSession usecases
      presentation/  AuthBloc, LoginPage, shared form widgets
    posts/
      data/        PostModel, PaginatedPostsModel, PostsRemoteDataSource, PostsRepositoryImpl
      domain/      Post/PaginatedPosts entities, PostsRepository interface, usecases
      presentation/  PostsBloc (list/search/pagination/refresh), PostDetailBloc,
                      DashboardPage (bottom-nav shell: Home tab + Profile tab + 3 "coming soon" tabs),
                      PostDetailPage
    profile/
      presentation/  ProfilePage (reads AuthBloc's state; dispatches logout) - embedded as the
                      dashboard's Profile tab, not pushed as its own route
  app.dart          Root widget: owns the app-wide AuthBloc, switches Login ⇄ Dashboard on its state
  main.dart          Single entry point for every environment
```

Rules this structure enforces:

- **Presentation never touches Dio or SharedPreferences.** Widgets only read Bloc state and dispatch
  events. `DioClient` and `LocalStorage` are the sole choke points for those packages.
- **Repositories return `Result<T>` (`Ok`/`Err`), never throw.** Every infrastructure exception
  (`AppException` subtype, thrown by data sources) is mapped to a typed `Failure` at the
  repository boundary (`core/error/error_mapper.dart`), so a Bloc can never receive a raw
  `DioException` or `FormatException`.
- **Dependency injection is constructor injection throughout.** `get_it` (`core/di/injection_container.dart`)
  is a composition root only — every class still takes its dependencies as constructor parameters,
  so any of them (Dio client, data source, repository) can be swapped for a mock/fake in tests without
  touching the class under test.

## Technology choices

| Concern | Package | Why |
|---|---|---|
| State management | `flutter_bloc` | See [Why Bloc](#why-bloc) below. |
| Networking | `dio` | Interceptors (for the bearer token), typed `DioException`, per-request timeouts. |
| Local persistence | `shared_preferences` | Simple, sufficient for a single access token + cached user profile. |
| Dependency injection | `get_it` | A minimal service locator used purely as a composition root; every registration still wires dependencies via constructors. |
| Value equality | `equatable` | Immutable entities/states compare by value, which is what makes Bloc state transitions and widget rebuilds predictable and testable. |
| Testing | `flutter_test`, `mocktail`, `bloc_test` | Mocktail avoids codegen for mocks; `bloc_test` gives concise `expect: () => [...]` state-sequence assertions. |

## Why Bloc

- **Explicit, testable state machine.** Every screen's async lifecycle (initial → loading → success/empty/failure)
  is a `sealed`/enum-backed state the Bloc emits deterministically in response to typed events - this is what
  `bloc_test`'s `expect: () => [...]` verifies directly, with no widget pumping required.
  Rather than sealed-class per state, `PostsState` uses a single immutable class with a `status` enum plus
  flags like `isLoadingMore`/`transientFailure` — the section 15 requirement to "avoid overly complicated
  state hierarchies" while still supporting independent in-flight indicators (initial load vs. load-more
  vs. refresh) without a combinatorial explosion of subclasses.
- **Business logic fully out of widgets.** `LoginPage`, `DashboardPage`, and `PostDetailPage` only read
  Bloc state and dispatch events; all decisions (when to fetch, when to debounce, when a page is
  exhausted) live in `AuthBloc`/`PostsBloc`/`PostDetailBloc`.
- **Cleanly separates session concerns from list concerns**, per the spec: `AuthBloc` and `PostsBloc`
  know nothing about each other; `DashboardPage` just reads both.

## Setup

Requirements: Flutter 3.19+ (developed against 3.44.8 / Dart 3.12.2), a configured platform toolchain
(Xcode/Android SDK/Chrome) for whichever target you run.

```bash
flutter pub get
```

## Environment configuration

`AppConfig` (`lib/core/config/app_config.dart`) reads three values via `String.fromEnvironment` /
`int.fromEnvironment`, supplied at build/run time with `--dart-define`. There is a single `main.dart`
for every environment — nothing in the app code changes, only these flags:

| Variable | Development | Staging | Production |
|---|---|---|---|
| `API_BASE_URL` | `https://dummyjson.com` | `https://dummyjson.com` | `https://dummyjson.com` |
| `PAGINATION_LIMIT` | `10` | `15` | `20` |
| `SEARCH_DEBOUNCE_MS` | `300` | `500` | `800` |

These directly drive behavior: `PAGINATION_LIMIT` is the page size sent as `limit` on every
`/posts`/`/posts/search` call, and `SEARCH_DEBOUNCE_MS` is the delay `PostsBloc` waits after the last
keystroke before it fires a search request (see `PostsBloc._onSearchQueryChanged`).

## Running the app

```bash
# Development
flutter run \
  --dart-define=API_BASE_URL=https://dummyjson.com \
  --dart-define=PAGINATION_LIMIT=10 \
  --dart-define=SEARCH_DEBOUNCE_MS=300

# Staging
flutter run \
  --dart-define=API_BASE_URL=https://dummyjson.com \
  --dart-define=PAGINATION_LIMIT=15 \
  --dart-define=SEARCH_DEBOUNCE_MS=500

# Production
flutter run \
  --dart-define=API_BASE_URL=https://dummyjson.com \
  --dart-define=PAGINATION_LIMIT=20 \
  --dart-define=SEARCH_DEBOUNCE_MS=800
```

Running `flutter run` with no `--dart-define` flags at all also works — `AppConfig`'s defaults match
the Development values above.

## Testing

```bash
flutter test
```

Coverage (writes `coverage/lcov.info`):

```bash
flutter test --coverage
```

To view it as HTML (requires `lcov`, e.g. `brew install lcov`):

```bash
genhtml coverage/lcov.info -o coverage/html && open coverage/html/index.html
```

Current coverage of everything exercised by the suite (core + both features' data/domain/presentation
layers) is **111 tests, ~91% line coverage**, comfortably above the 70% target for business logic. Test
files are organized 1:1 with `lib/`, under `test/`, using the `methodName_scenario_expectedResult` naming
convention (e.g. `login_withValidCredentials_returnsUserAndStoresToken`,
`fetchPosts_onNetworkError_emitsFailureState`). Network-layer tests (`test/core/network/dio_client_test.dart`)
use a fake `HttpClientAdapter` that records the outgoing `RequestOptions` instead of hitting a real
network or a mocking package, so HTTP method/path/query-params/headers are asserted directly.

## Authentication

Log in with any valid DummyJSON credentials, e.g.:

```
username: emilys
password: emilyspass
```

or

```
username: michaelw
password: michaelwpass
```

On success, the access token and user profile are persisted locally. Restarting the app calls
`GET /auth/me` to re-validate the stored token before restoring the session; an expired/invalid token
is cleared and the user is returned to the login screen. If the device is offline at startup, the
last-known cached profile is used instead of forcing a logout (see `AuthRepositoryImpl.restoreSession`).

## Design reference

The `uis/` folder contains the supplied design reference (color roles + login/dashboard/profile mocks),
and the UI matches its structure element-for-element: the gradient-header login card (with Remember me,
Forgot password, an "or" divider, and Login with Google), the dashboard's greeting header, search bar,
horizontal Featured Posts strip, Recent Posts list, and 5-item bottom nav (Home / Top Rate / News / Chat
/ Profile), and the profile screen's avatar-with-camera-badge, name, grouped menu list, and Log Out.

A handful of elements the mock shows have no backing DummyJSON endpoint or spec-required feature
(Google login, password recovery, Top Rate/News/Chat, and the profile menu's Settings/Friends/
Favourites/Reviews/Followers rows). Rather than either break the visual match by omitting them, or
silently do nothing on tap (a "dead" control), each shows an explicit "coming soon" message - the exact
pattern the spec itself sanctions for "Register" in section 8. See
[Assumptions & known limitations](#assumptions--known-limitations) for the full list and reasoning.

## Assumptions & known limitations

- **"Register", "Login with Google", "Forgot password", and the profile menu's Settings / My Friends /
  My Favourite / Latest Reviews / Followers rows are real, tappable UI that show a "coming soon"
  message.** None are backed by a DummyJSON endpoint, so rather than fabricate a flow or silently ignore
  the tap, each is honest about not being implemented yet — consistent with spec section 8's own
  "Register/Coming Soon option".
- **"Remember me" is real, not decorative**: it defaults to checked (so the spec's mandatory
  persist/restore-session behavior holds with no user action needed) and, if unchecked at login,
  intentionally skips persisting that session — it still works for the rest of the app run, it just
  won't survive a restart. See `AuthRepositoryImpl.login`.
- **The bottom nav's Top Rate/News/Chat tabs show a "coming soon" state** rather than fabricated
  content — DummyJSON has no corresponding endpoint and the spec doesn't require these features. Home
  and Profile are the two tabs with real functionality.
- **"Featured Posts" is real data, client-curated**: DummyJSON has no "featured" flag, so this strip
  shows the top 5 by-likes posts from the feed already loaded for Home, computed locally rather than
  fetched separately. It's hidden while searching, since "featured" doesn't apply to filtered results.
  Its "View All" scrolls to the Recent Posts list below (a genuine destination) instead of being a dead
  link or opening an arbitrary single post.
- **Post cards show `userId`, likes, views, and the first tag** rather than a fabricated author
  name/avatar/timestamp, since DummyJSON posts don't include those fields.
- **The login screen's field is labeled "Username", not "Email Address"** as in the mock — DummyJSON
  authenticates by username, and labeling it "Email Address" would be actively misleading about what to
  type in.
- **The Google login button's mark is a plain lettered badge, not Google's trademarked four-color "G"
  logo** — avoids bundling a brand asset for a button that's explicitly a "coming soon" placeholder.
- **The `Success` color role in the design reference shared its hex value with `Surface`**, which reads
  as a labeling slip in the source file; `AppColors.surface` uses the neutral light gray actually
  visible behind the mock's input fields instead of duplicating the success color (documented in
  `app_colors.dart`).
- **DummyJSON's login tokens are requested with `expiresInMins: 30`** — long enough for normal manual
  testing; session restoration re-validates via `/auth/me` regardless.
- **Invalid login credentials return HTTP 400** (`{"message": "Invalid credentials"}`), not 401 —
  verified directly against the live API. `DioClient` maps this to a `ValidationFailure`, while an
  invalid/expired token on `GET /auth/me` genuinely does return 401 (`UnauthorizedFailure`), which is
  what session restoration relies on to distinguish "bad login attempt" from "stale session". Since the
  login screen only ever displays `failure.message`, this shows the server's actual message
  ("Invalid credentials") either way.
