// This is a basic Flutter widget test.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:health_system/main.dart';
import 'package:health_system/data/api/api_client.dart';
import 'package:health_system/data/mock/health_data_repository.dart';
import 'package:health_system/presentation/providers/settings_provider.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final apiClient = ApiClient();
    final settingsProvider = SettingsProvider(
      apiClient: apiClient,
      prefs: prefs,
    );
    await settingsProvider.init();
    final repository = HealthDataRepository(prefs);

    await tester.pumpWidget(HealthApp(
      repository: repository,
      apiClient: apiClient,
      settingsProvider: settingsProvider,
    ));

    // Verify that the app loads with the dashboard
    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });
}
