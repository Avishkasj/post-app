# Posts App
<img width="1206" height="2622" alt="Simulator Screenshot - iPhone 17 Pro - 2026-08-26 at 20 59 43" src="https://github.com/user-attachments/assets/0c0be9ef-b3d9-416b-a13e-5fd1d88731dc" />
<img width="1206" height="2622" alt="Simulator Screenshot - iPhone 17 Pro - 2026-08-26 at 20 59 36" src="https://github.com/user-attachments/assets/520ba2bf-ab6d-4317-a51c-a3221ab9b373" />
<img width="1206" height="2622" alt="Simulator Screenshot - iPhone 17 Pro - 2026-08-26 at 20 59 39" src="https://github.com/user-attachments/assets/98a70830-0ebe-46f2-ba2a-a98d7c10001a" />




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
