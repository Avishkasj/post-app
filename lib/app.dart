import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection_container.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/posts/presentation/pages/dashboard_page.dart';

/// A single, app-lifetime [ScaffoldMessenger] key.
///
/// [_AuthGate] swaps between [_SplashView], [LoginPage], and
/// [DashboardPage] as [AuthBloc]'s state changes - which means a
/// `BlocListener` placed *inside* e.g. `LoginPage` would be torn down and
/// rebuilt every time the login attempt transitions through
/// `AuthLoading`, missing the very state change (a login failure) it
/// exists to react to. Showing snackbars through this app-level key
/// instead of `ScaffoldMessenger.of(context)` lets the listener live at
/// the stable `_AuthGate` level, above all of those swaps.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Root widget. Owns the single, app-wide [AuthBloc] and switches between
/// the unauthenticated (login) and authenticated (dashboard) widget trees
/// based on its state - this is "session restoration represented in the
/// Bloc/state architecture" per the spec: there is no separate router
/// guard duplicating what [AuthBloc] already knows.
class PostsApp extends StatelessWidget {
  const PostsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>(
      create: (_) => sl<AuthBloc>()..add(const AuthStarted()),
      child: MaterialApp(
        title: 'Posts App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => current is AuthUnauthenticated && current.failure != null,
      listener: (context, state) {
        final failure = (state as AuthUnauthenticated).failure!;
        rootScaffoldMessengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(failure.message), backgroundColor: AppColors.critical),
          );
      },
      builder: (context, state) {
        return switch (state) {
          AuthAuthenticated() => const DashboardPage(),
          AuthInitial() || AuthLoading() => const _SplashView(),
          AuthUnauthenticated() => const LoginPage(),
        };
      },
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.white),
      ),
    );
  }
}
