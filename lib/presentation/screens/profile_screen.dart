import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/models.dart';
import '../providers/user_profile_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profile),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          // Connect UserProfileProvider to AuthProvider when authenticated
          if (authProvider.isAuthenticated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<UserProfileProvider>().setAuthProvider(authProvider);
            });
          }

          // Check if user is logged in
          if (!authProvider.isAuthenticated) {
            return _buildUnauthenticatedView(context);
          }

          return Consumer<UserProfileProvider>(
            builder: (context, provider, child) {
              final profile = provider.profile;

              return SingleChildScrollView(
                child: Column(
                  children: [
                    // Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primaryBlue, Color(0xFF64B5F6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 48,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            authProvider.username ??
                                (profile.name.isEmpty
                                    ? AppStrings.clickToSetup
                                    : profile.name),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Stats Cards
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatItem(
                              icon: Icons.height,
                              label: AppStrings.height,
                              value: profile.height > 0
                                  ? '${profile.height.toInt()}${AppStrings.cm}'
                                  : '--',
                            ),
                          ),
                          Expanded(
                            child: _StatItem(
                              icon: Icons.monitor_weight,
                              label: AppStrings.weight,
                              value: profile.weight > 0
                                  ? '${profile.weight.toInt()}${AppStrings.kg}'
                                  : '--',
                            ),
                          ),
                          Expanded(
                            child: _StatItem(
                              icon: Icons.flag,
                              label: AppStrings.targetWeight,
                              value: profile.targetWeight > 0
                                  ? '${profile.targetWeight.toInt()}${AppStrings.kg}'
                                  : '--',
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Menu Items
                    _MenuItem(
                      icon: Icons.edit,
                      label: AppStrings.editProfile,
                      onTap: () => _showEditProfileModal(context, profile),
                    ),
                    _MenuItem(
                      icon: Icons.history,
                      label: AppStrings.viewHistory,
                      onTap: () {},
                    ),
                    _MenuItem(
                      icon: Icons.download,
                      label: AppStrings.dataExport,
                      onTap: () {},
                    ),
                    _MenuItem(
                      icon: Icons.settings,
                      label: AppStrings.settings,
                      onTap: () => _openSettings(context),
                    ),
                    // Logout
                    _MenuItem(
                      icon: Icons.logout,
                      label: '退出登录',
                      onTap: () => _handleLogout(context),
                      color: AppColors.error,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildUnauthenticatedView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline,
                size: 60,
                color: AppColors.primaryBlue,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '未登录',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '登录后可同步您的健康数据',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const LoginScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.login),
              label: const Text('登录 / 注册'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _openSettings(context),
              icon: const Icon(Icons.settings),
              label: const Text(AppStrings.serverSettings),
            ),
          ],
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('提示'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.of(context).pop();
            },
            child: const Text('确定', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  void _showEditProfileModal(BuildContext context, UserProfile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => EditProfileModal(profile: profile),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primaryBlue, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.textSecondary),
      title: Text(label, style: color != null ? TextStyle(color: color) : null),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
      onTap: onTap,
    );
  }
}

class EditProfileModal extends StatefulWidget {
  final UserProfile profile;

  const EditProfileModal({super.key, required this.profile});

  @override
  State<EditProfileModal> createState() => _EditProfileModalState();
}

class _EditProfileModalState extends State<EditProfileModal> {
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _targetWeightController;
  late Gender _selectedGender;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _ageController = TextEditingController(
      text: widget.profile.age > 0 ? widget.profile.age.toString() : '',
    );
    _heightController = TextEditingController(
      text: widget.profile.height > 0 ? widget.profile.height.toString() : '',
    );
    _weightController = TextEditingController(
      text: widget.profile.weight > 0 ? widget.profile.weight.toString() : '',
    );
    _targetWeightController = TextEditingController(
      text: widget.profile.targetWeight > 0
          ? widget.profile.targetWeight.toString()
          : '',
    );
    _selectedGender = widget.profile.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  AppStrings.editProfile,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Name
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: AppStrings.name,
                hintText: '请输入姓名',
              ),
            ),
            const SizedBox(height: 16),

            // Age
            TextField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: AppStrings.age,
                hintText: '请输入年龄',
              ),
            ),
            const SizedBox(height: 16),

            // Gender
            const Text(
              AppStrings.gender,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedGender = Gender.male),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedGender == Gender.male
                            ? AppColors.primaryOrange
                            : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _selectedGender == Gender.male
                              ? AppColors.primaryOrange
                              : AppColors.textHint,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('👨', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.male,
                            style: TextStyle(
                              color: _selectedGender == Gender.male
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: _selectedGender == Gender.male
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => _selectedGender = Gender.female),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _selectedGender == Gender.female
                            ? AppColors.primaryOrange
                            : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _selectedGender == Gender.female
                              ? AppColors.primaryOrange
                              : AppColors.textHint,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('👩', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.female,
                            style: TextStyle(
                              color: _selectedGender == Gender.female
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: _selectedGender == Gender.female
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Height
            TextField(
              controller: _heightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: AppStrings.heightCm,
                hintText: '请输入身高',
              ),
            ),
            const SizedBox(height: 16),

            // Weight
            TextField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: AppStrings.weightKg,
                hintText: '请输入体重',
              ),
            ),
            const SizedBox(height: 16),

            // Target Weight
            TextField(
              controller: _targetWeightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: AppStrings.targetWeightKg,
                hintText: '请输入目标体重',
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(AppStrings.cancel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    child: const Text(AppStrings.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _saveProfile() async {
    final provider = context.read<UserProfileProvider>();

    await provider.updateProfileFields(
      name: _nameController.text.trim(),
      age: int.tryParse(_ageController.text),
      gender: _selectedGender,
      height: double.tryParse(_heightController.text),
      weight: double.tryParse(_weightController.text),
      targetWeight: double.tryParse(_targetWeightController.text),
    );

    // Refresh dashboard BMI
    context.read<DashboardProvider>().refresh();

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('健康档案已保存')),
      );
    }
  }
}
