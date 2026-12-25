import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pacak/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:pacak/features/auth/presentation/bloc/auth_state.dart';
import 'package:pacak/features/auth/presentation/pages/home_page.dart';
import 'package:pacak/features/auth/presentation/pages/login_page.dart';
import 'package:pacak/features/auth/presentation/pages/splash_page.dart';
import 'package:pacak/features/category/presentation/bloc/category_bloc.dart';
import 'package:pacak/features/category/presentation/pages/category_page.dart';
import 'package:pacak/features/inventory/presentation/bloc/inventory_bloc.dart';
import 'package:pacak/features/inventory/presentation/pages/inventory_page.dart';
import 'package:pacak/features/product/presentation/bloc/product_bloc.dart';
import 'package:pacak/features/product/presentation/pages/product_page.dart';
import 'package:pacak/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:pacak/features/warehouse/presentation/bloc/warehouse_bloc.dart';
import 'package:pacak/features/warehouse/presentation/pages/warehouse_page.dart';
import 'package:pacak/injection_container.dart' as di;

class AppRouter {
  final AuthBloc authBloc;

  AppRouter({required this.authBloc});

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isGoingToLogin = state.matchedLocation == '/login';
      final isGoingToSplash = state.matchedLocation == '/splash';

      if (authState is AuthUnauthenticated || authState is AuthError) {
        return isGoingToLogin ? null : '/login';
      }

      if (authState is AuthAuthenticated) {
        if (isGoingToLogin || isGoingToSplash) {
          return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => BlocProvider(
          create: (_) => di.sl<CategoryBloc>(),
          child: const CategoryPage(),
        ),
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => BlocProvider(
          create: (_) => di.sl<ProductBloc>(),
          child: const ProductPage(),
        ),
      ),
      GoRoute(
        path: '/inventory',
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => di.sl<InventoryBloc>()),
            BlocProvider(create: (_) => di.sl<SyncBloc>()),
          ],
          child: const InventoryPage(),
        ),
      ),
      GoRoute(
        path: '/warehouses',
        builder: (context, state) => BlocProvider(
          create: (_) => di.sl<WarehouseBloc>(),
          child: const WarehousePage(),
        ),
      ),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
