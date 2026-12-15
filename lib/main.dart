import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/chat_repository.dart';
import 'data/repositories/family_repository.dart';
import 'data/repositories/health_repository.dart';
import 'data/repositories/weather_repository.dart';
import 'data/services/notification_service.dart';
import 'firebase_options.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/chat_viewmodel.dart';
import 'viewmodels/exercise_viewmodel.dart';
import 'viewmodels/family_viewmodel.dart';
import 'viewmodels/health_profile_viewmodel.dart';
import 'viewmodels/health_record_viewmodel.dart';
import 'viewmodels/meal_viewmodel.dart';
import 'viewmodels/reminder_viewmodel.dart';
import 'viewmodels/water_intake_viewmodel.dart';
import 'viewmodels/weather_viewmodel.dart';
import 'viewmodels/weekly_stats_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await initializeDateFormatting('vi', null);
  } catch (e) {
    debugPrint('Date formatting init notice: $e');
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init notice: $e');
  }

  try {
    await NotificationService.initialize();
  } catch (e) {
    debugPrint('Notification init notice: $e');
  }

  runApp(const SucKhoeApp());
}

class SucKhoeApp extends StatefulWidget {
  const SucKhoeApp({super.key});

  @override
  State<SucKhoeApp> createState() => _SucKhoeAppState();
}

class _SucKhoeAppState extends State<SucKhoeApp> {
  late final AuthRepository _authRepository;
  late final HealthRepository _healthRepository;
  late final ChatRepository _chatRepository;
  late final WeatherRepository _weatherRepository;
  late final FamilyRepository _familyRepository;
  late final AuthViewModel _authViewModel;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authRepository = AuthRepository();
    _healthRepository = HealthRepository();
    _chatRepository = ChatRepository();
    _weatherRepository = WeatherRepository();
    _familyRepository = FamilyRepository();
    _authViewModel = AuthViewModel(repository: _authRepository);
    _router = createRouter(_authViewModel);
  }

  @override
  void dispose() {
    _router.dispose();
    _authViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>.value(value: _authViewModel),
        ChangeNotifierProvider(
          create: (_) => HealthProfileViewModel(repository: _healthRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => HealthRecordViewModel(repository: _healthRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => WaterIntakeViewModel(repository: _healthRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ExerciseViewModel(repository: _healthRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => MealViewModel(
            healthRepository: _healthRepository,
            chatRepository: _chatRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ReminderViewModel(repository: _healthRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ChatViewModel(repository: _chatRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => WeatherViewModel(repository: _weatherRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => WeeklyStatsViewModel(repository: _healthRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => FamilyViewModel(repository: _familyRepository),
        ),
      ],
      child: MaterialApp.router(
        title: 'SứcKhỏe+',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
