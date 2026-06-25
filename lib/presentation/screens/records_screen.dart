import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/models.dart';
import '../providers/health_records_provider.dart';
import '../providers/auth_provider.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Connect providers to AuthProvider when authenticated
        if (authProvider.isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<HealthRecordsProvider>().setAuthProvider(authProvider);
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(AppStrings.history),
          ),
          body: Consumer<HealthRecordsProvider>(
            builder: (context, provider, child) {
              return Column(
                children: [
                  // Filter Tabs
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        _FilterTab(
                          label: AppStrings.all,
                          isSelected:
                              provider.currentFilter == RecordFilter.all,
                          onTap: () => provider.setFilter(RecordFilter.all),
                        ),
                        const SizedBox(width: 12),
                        _FilterTab(
                          label: AppStrings.exercise,
                          isSelected:
                              provider.currentFilter == RecordFilter.exercise,
                          onTap: () =>
                              provider.setFilter(RecordFilter.exercise),
                        ),
                        const SizedBox(width: 12),
                        _FilterTab(
                          label: AppStrings.diet,
                          isSelected:
                              provider.currentFilter == RecordFilter.diet,
                          onTap: () => provider.setFilter(RecordFilter.diet),
                        ),
                      ],
                    ),
                  ),

                  // Records List
                  Expanded(
                    child: provider.filteredRecords.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: () async {
                              provider.refresh();
                            },
                            child: ListView.builder(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: provider.filteredRecords.length,
                              itemBuilder: (context, index) {
                                final record = provider.filteredRecords[index];
                                if (record is ExerciseRecord) {
                                  return _ExerciseRecordCard(record: record);
                                } else if (record is DietRecord) {
                                  return _DietRecordCard(record: record);
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 64,
            color: AppColors.textHint.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            AppStrings.noRecords,
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            AppStrings.addFirstRecord,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primaryGreen : AppColors.textHint,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExerciseRecordCard extends StatelessWidget {
  final ExerciseRecord record;

  const _ExerciseRecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('MM/dd HH:mm', 'zh_CN').format(record.timestamp);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  record.typeIcon,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        record.typeName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        timeStr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.timer,
                        label: '${record.duration}${AppStrings.min}',
                      ),
                      const SizedBox(width: 12),
                      _InfoChip(
                        icon: Icons.speed,
                        label: record.intensityName,
                      ),
                      const SizedBox(width: 12),
                      _InfoChip(
                        icon: Icons.local_fire_department,
                        label: '${record.calories}${AppStrings.caloriesUnit}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DietRecordCard extends StatelessWidget {
  final DietRecord record;

  const _DietRecordCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('MM/dd HH:mm', 'zh_CN').format(record.timestamp);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryOrange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  record.mealTypeIcon,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        record.foodName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        timeStr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    record.mealTypeName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.scale,
                        label: '${record.portion}${AppStrings.portionUnit}',
                      ),
                      const SizedBox(width: 12),
                      _InfoChip(
                        icon: Icons.local_fire_department,
                        label:
                            '${record.nutrients.calories}${AppStrings.caloriesUnit}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textHint),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
