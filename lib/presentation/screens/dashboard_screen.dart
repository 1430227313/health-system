import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/models.dart';
import '../providers/providers.dart';
import '../providers/auth_provider.dart';
import '../widgets/widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Connect providers to AuthProvider when authenticated
        if (authProvider.isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<DashboardProvider>().setAuthProvider(authProvider);
            context.read<UserProfileProvider>().setAuthProvider(authProvider);
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.appName),
            actions: [
              IconButton(
                icon: const Icon(Icons.person_outline),
                onPressed: () {
                  // Navigate to profile
                },
              ),
            ],
          ),
          body: Consumer2<DashboardProvider, UserProfileProvider>(
            builder: (context, dashboardProvider, profileProvider, child) {
              final profile = profileProvider.profile;
              final stats = dashboardProvider.todayStats;

              return RefreshIndicator(
                onRefresh: () async {
                  dashboardProvider.refresh();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with date and BMI
                      _buildHeader(profile),
                      const SizedBox(height: 16),

                      // Stats Cards
                      _buildStatsCards(stats, profile, dashboardProvider),
                      const SizedBox(height: 16),

                      // Calorie Trend
                      _buildCalorieTrend(dashboardProvider),
                      const SizedBox(height: 16),

                      // Distribution Analysis
                      _buildDistributionAnalysis(dashboardProvider),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeader(UserProfile profile) {
    final now = DateTime.now();
    final dateStr = DateFormat('yyyy年M月d日EEEE', 'zh_CN').format(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateStr,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              AppStrings.appName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'BMI: ${profile.bmiString}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryGreen,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsCards(
      DailyStats stats, UserProfile profile, DashboardProvider provider) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.8,
      children: [
        StatCard(
          icon: Icons.restaurant,
          value: '${stats.intakeCalories} ${AppStrings.caloriesUnit}',
          label: AppStrings.todayIntake,
          accentColor: AppColors.primaryGreen,
        ),
        StatCard(
          icon: Icons.local_fire_department,
          value: '${stats.burnCalories} ${AppStrings.caloriesUnit}',
          label: AppStrings.todayBurn,
          accentColor: AppColors.primaryBlue,
        ),
        StatCard(
          icon: Icons.timer,
          value: '${provider.weeklyExerciseMinutes} ${AppStrings.min}',
          label: AppStrings.weeklyExercise,
          accentColor: AppColors.primaryOrange,
        ),
        StatCard(
          icon: Icons.monitor_weight,
          value: profile.bmiString,
          label: AppStrings.currentBmi,
          accentColor: AppColors.primaryGreen,
        ),
      ],
    );
  }

  Widget _buildCalorieTrend(DashboardProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              AppStrings.calorieTrend,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            ToggleButtons(
              isSelected: [
                provider.currentPeriod == TrendPeriod.week,
                provider.currentPeriod == TrendPeriod.month,
              ],
              onPressed: (index) {
                provider.setTrendPeriod(
                  index == 0 ? TrendPeriod.week : TrendPeriod.month,
                );
              },
              borderRadius: BorderRadius.circular(8),
              constraints: const BoxConstraints(minWidth: 50, minHeight: 32),
              children: const [
                Text(AppStrings.week),
                Text(AppStrings.month),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SimpleLineChart(
          data: provider.currentStats,
          title: '',
          emptyText: AppStrings.noTrendData,
        ),
      ],
    );
  }

  Widget _buildDistributionAnalysis(DashboardProvider provider) {
    // Convert exercise type distribution to display format
    final exerciseDist = <String, int>{};
    for (var entry in provider.exerciseDistribution.entries) {
      String name;
      switch (entry.key) {
        case ExerciseType.running:
          name = '跑步';
          break;
        case ExerciseType.swimming:
          name = '游泳';
          break;
        case ExerciseType.fitness:
          name = '健身';
          break;
        case ExerciseType.cycling:
          name = '骑行';
          break;
        case ExerciseType.yoga:
          name = '瑜伽';
          break;
        case ExerciseType.other:
          name = '其他';
          break;
      }
      exerciseDist[name] = entry.value;
    }

    final nutrients = provider.nutrientDistribution;
    final nutrientDist = <String, int>{
      '蛋白质': nutrients.protein.toInt(),
      '碳水': nutrients.carbs.toInt(),
      '脂肪': nutrients.fat.toInt(),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppStrings.distributionAnalysis,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        SimplePieChart(
          data: exerciseDist,
          title: AppStrings.exerciseDistribution,
          emptyText: AppStrings.noExerciseData,
          unit: 'h',
        ),
        const SizedBox(height: 12),
        SimplePieChart(
          data: nutrientDist,
          title: AppStrings.nutrientDistribution,
          emptyText: AppStrings.noNutrientData,
          unit: 'g',
        ),
      ],
    );
  }
}
