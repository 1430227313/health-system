import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/server_config.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _urlController = TextEditingController(text: settings.currentModeUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _handleTestConnection() async {
    final settings = context.read<SettingsProvider>();
    settings.clearTestResult();
    await settings.testConnection(_urlController.text.trim());

    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    if (settings.testResult == ConnectionTestResult.success) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.connectionSuccess)),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(settings.errorMessage ?? AppStrings.connectionFailed),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _handleSave() async {
    final settings = context.read<SettingsProvider>();
    final authProvider = context.read<AuthProvider>();
    final wasAuthenticated = authProvider.isAuthenticated;

    final success = await settings.saveUrl(
      _urlController.text.trim(),
      authProvider: authProvider,
    );

    if (!mounted) return;

    if (success) {
      var message = AppStrings.serverSettingsSaved;
      if (wasAuthenticated && !authProvider.isAuthenticated) {
        message = '${AppStrings.serverSettingsSaved}，${AppStrings.serverSettingsHint}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(settings.errorMessage ?? '保存失败'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.serverSettings),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  AppStrings.serverMode,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<ServerMode>(
                  segments: const [
                    ButtonSegment(
                      value: ServerMode.cloud,
                      label: Text(AppStrings.cloudServer),
                      icon: Icon(Icons.cloud_outlined),
                    ),
                    ButtonSegment(
                      value: ServerMode.local,
                      label: Text(AppStrings.localServer),
                      icon: Icon(Icons.lan_outlined),
                    ),
                  ],
                  selected: {settings.mode},
                  onSelectionChanged: (selection) {
                    settings.switchMode(selection.first);
                    _urlController.text = settings.currentModeUrl;
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  settings.mode == ServerMode.cloud
                      ? AppStrings.cloudServerDesc
                      : AppStrings.localServerDesc,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _urlController,
                  decoration: InputDecoration(
                    labelText: AppStrings.serverUrl,
                    hintText: settings.mode == ServerMode.cloud
                        ? AppStrings.cloudUrlHint
                        : AppStrings.localUrlHint,
                    prefixIcon: const Icon(Icons.link),
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => settings.clearTestResult(),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppStrings.currentServerUrl,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        settings.activeUrl,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (settings.testResult == ConnectionTestResult.success) ...[
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Icon(Icons.check_circle, color: AppColors.primaryGreen),
                      SizedBox(width: 8),
                      Text(
                        AppStrings.connectionSuccess,
                        style: TextStyle(color: AppColors.primaryGreen),
                      ),
                    ],
                  ),
                ],
                if (settings.testResult == ConnectionTestResult.failure) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          settings.errorMessage ?? AppStrings.connectionFailed,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: settings.isTesting ? null : _handleTestConnection,
                  icon: settings.isTesting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wifi_tethering),
                  label: Text(AppStrings.testConnection),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _handleSave,
                  icon: const Icon(Icons.save),
                  label: const Text(AppStrings.saveSettings),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
