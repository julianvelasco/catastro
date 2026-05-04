import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/pages/splash_page.dart';
import '../../presentation/pages/onboarding_page.dart';
import '../../features/mapa/presentation/pages/mapa_catastral_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/predio/presentation/pages/predio_list_page.dart';
import '../../features/predio/presentation/pages/predio_form_page.dart';
import '../../features/predio/presentation/bloc/predio_bloc.dart';
import '../../injection_container.dart' as di;

import '../../presentation/pages/main_page.dart';
import '../../features/predio/domain/entities/predio.dart';
import '../../features/predio/presentation/pages/predio_detail_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Rutas protegidas que requieren autenticación
      final protectedRoutes = ['/home', '/mapa', '/predios', '/predio-form'];
      final currentPath = state.uri.path;
      
      // Por ahora, permitir acceso - en producción verificar AuthBloc state
      // if (protectedRoutes.any((r) => currentPath.startsWith(r))) {
      //   // TODO: Verificar si hay usuario autenticado
      //   // return '/login';
      // }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
          path: '/register', builder: (context, state) => const RegisterPage()),
      GoRoute(path: '/home', builder: (context, state) => const MainPage()),
      GoRoute(
          path: '/mapa',
          builder: (context, state) => const MapaCatastralPage()),
      GoRoute(
        path: '/predios',
        builder: (context, state) => BlocProvider(
          create: (_) => di.di<PredioBloc>(),
          child: const PredioListPage(),
        ),
      ),
      GoRoute(
        path: '/predio-detail',
        builder: (context, state) {
          final predio = state.extra as Predio;
          return PredioDetailPage(predio: predio);
        },
      ),
      GoRoute(
        path: '/predio-form',
        builder: (context, state) {
          final editingPredio = state.extra as Predio?;
          return BlocProvider(
            create: (_) => di.di<PredioBloc>(),
            child: PredioFormPage(editingPredio: editingPredio),
          );
        },
      ),
    ],
  );
}
