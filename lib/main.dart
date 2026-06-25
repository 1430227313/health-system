import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'data/api/api_client.dart';
import 'data/remote/remote_health_data_source.dart';
import 'data/mock/health_data_repository.dart';
import 'presentation/providers/providers.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/records_screen.dart';
import 'presentation/screens/add_entry_screen.dart';
import 'presentation/screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize intl locale data for Chinese
  Intl.defaultLocale = 'zh_CN';
  await initializeDateFormatting('zh_CN', null);

  // Create a single shared ApiClient instance for the entire app
  final prefs = await SharedPreferences.getInstance();
  final apiClient = ApiClient();
  final settingsProvider = SettingsProvider(
    apiClient: apiClient,
    prefs: prefs,
  );
  await settingsProvider.init();

  final remoteDataSource = RemoteHealthDataSource(apiClient: apiClient);
  final repository = HealthDataRepository(prefs, remoteDataSource: remoteDataSource);

  runApp(HealthApp(
    repository: repository,
    apiClient: apiClient,
    settingsProvider: settingsProvider,
  ));
}

class HealthApp extends StatelessWidget {
  final HealthDataRepository repository;
  final ApiClient apiClient;
  final SettingsProvider settingsProvider;

  const HealthApp({
    super.key,
    required this.repository,
    required this.apiClient,
    required this.settingsProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(apiClient: apiClient),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProfileProvider(repository),
        ),
        ChangeNotifierProvider(
          create: (_) => HealthRecordsProvider(repository),
        ),
        ChangeNotifierProvider(
          create: (_) => DashboardProvider(repository),
        ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const MainScreen(),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _screens.addAll([
      const DashboardScreen(),
      const RecordsScreen(),
      AddEntryScreen(
        onRecordAdded: () {
          // Switch to records tab after adding
          setState(() => _currentIndex = 1);
        },
      ),
      const ProfileScreen(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: AppStrings.home,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment),
            label: AppStrings.records,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: AppStrings.add,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: AppStrings.profile,
          ),
        ],
      ),
    );
  }
}
