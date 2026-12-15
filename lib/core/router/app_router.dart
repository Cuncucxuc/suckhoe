import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../views/auth/screens/splash_screen.dart';
import '../../views/auth/screens/login_screen.dart';
import '../../views/auth/screens/register_screen.dart';
import '../../views/auth/screens/forgot_password_screen.dart';
import '../../views/main/screens/main_screen.dart';
import '../../views/health_profile/screens/health_profile_list_screen.dart';
import '../../views/health_profile/screens/add_edit_profile_screen.dart';
import '../../views/health_records/screens/health_records_screen.dart';
import '../../views/health_records/screens/add_health_record_screen.dart';
import '../../views/water/screens/water_intake_screen.dart';
import '../../views/exercise/screens/exercise_screen.dart';
import '../../views/exercise/screens/add_exercise_screen.dart';
import '../../views/nutrition/screens/nutrition_screen.dart';
import '../../views/reminders/screens/reminders_screen.dart';
import '../../views/reminders/screens/add_reminder_screen.dart';
import '../../views/chat/screens/chat_screen.dart';
import '../../views/profile/screens/profile_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(AuthViewModel authViewModel) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: authViewModel,
    redirect: (context, state) {
      final path = state.uri.path;
      final isAuthRoute = path == '/login' ||
          path == '/register' ||
          path == '/forgot-password';

      if (path == '/splash') return null;

      if (!authViewModel.isAuthenticated &&
          authViewModel.status != AuthStatus.initial &&
          !isAuthRoute) {
        return '/login';
      }

      if (authViewModel.isAuthenticated && isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, _) => const MainScreen(),
        routes: [
          GoRoute(
            path: 'profiles',
            builder: (_, _) => const HealthProfileListScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_, _) => const AddEditProfileScreen(),
              ),
              GoRoute(
                path: 'edit/:id',
                builder: (_, state) => AddEditProfileScreen(
                  profileId: state.pathParameters['id'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'records',
            builder: (_, _) => const HealthRecordsScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_, _) => const AddHealthRecordScreen(),
              ),
            ],
          ),
          GoRoute(path: 'water', builder: (_, _) => const WaterIntakeScreen()),
          GoRoute(
            path: 'exercise',
            builder: (_, _) => const ExerciseScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_, _) => const AddExerciseScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'nutrition',
            builder: (_, _) => const NutritionScreen(),
          ),
          GoRoute(
            path: 'reminders',
            builder: (_, _) => const RemindersScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_, _) => const AddReminderScreen(),
              ),
            ],
          ),
          GoRoute(path: 'chat', builder: (_, _) => const ChatScreen()),
          GoRoute(path: 'profile', builder: (_, _) => const ProfileScreen()),
        ],
      ),
    ],
  );
}
