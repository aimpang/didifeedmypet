import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme.dart';
import '../services/storage_service.dart';
import '../models/pet.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final DateTime _today = DateTime.now();
  late DateTime _currentWeekStart;
  String? _activePetId;

  @override
  void initState() {
    super.initState();
    // find start of week (Monday)
    int offset = _today.weekday - 1;
    _currentWeekStart = _today.subtract(Duration(days: offset));
  }

  void _prevWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
    });
  }

  void _nextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
    });
  }

  IconData _getPetIcon(String type) {
    switch (type) {
      case 'Dog': return Icons.pets;
      case 'Cat': return Icons.auto_awesome;
      case 'Fish': return Icons.water_drop;
      case 'Bird': return Icons.flutter_dash;
      case 'Rabbit': return Icons.cruelty_free;
      default: return Icons.more_horiz;
    }
  }

  /// Groups feedings by day, returns list of (date, count) sorted descending.
  List<MapEntry<DateTime, int>> _getRecentDays(StorageService storage, String petId, bool isPremium) {
    var feedings = storage.getFeedingsForPet(petId);

    // Enforce 30-day limit for free users
    if (!isPremium) {
      final cutoff = DateTime.now().subtract(const Duration(days: 30));
      feedings = feedings.where((f) => f.timestamp.isAfter(cutoff)).toList();
    }

    final Map<String, int> grouped = {};
    final Map<String, DateTime> dateKeys = {};
    for (final f in feedings) {
      final key = '${f.timestamp.year}-${f.timestamp.month}-${f.timestamp.day}';
      grouped[key] = (grouped[key] ?? 0) + 1;
      dateKeys[key] = DateTime(f.timestamp.year, f.timestamp.month, f.timestamp.day);
    }

    final entries = grouped.entries.map((e) => MapEntry(dateKeys[e.key]!, e.value)).toList();
    entries.sort((a, b) => b.key.compareTo(a.key));
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final isPremium = storage.isPremium;
    final pets = storage.pets;

    // Pet switcher state
    if (pets.isNotEmpty && (_activePetId == null || !pets.any((p) => p.id == _activePetId))) {
      _activePetId = pets.first.id;
    }

    final activePet = pets.isNotEmpty ? pets.firstWhere((p) => p.id == _activePetId) : null;

    final currentStreak = activePet != null
        ? storage.getCurrentStreak(activePet.id, activePet.mealsPerDay)
        : 0;
    final bestStreak = activePet != null
        ? storage.getBestStreak(activePet.id, activePet.mealsPerDay)
        : 0;

    final recentDays = activePet != null ? _getRecentDays(storage, activePet.id, isPremium) : <MapEntry<DateTime, int>>[];

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => context.pop(),
                            child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2A2A35)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Feeding History",
                            style: context.textStyles.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2A2A35),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Tracking ${activePet?.name ?? 'your pet'}'s journey",
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: const Color(0xFF45454F),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => context.push('/settings'),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE0E0E8)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 8,
                          )
                        ],
                      ),
                      child: const Icon(Icons.settings_rounded, color: Color(0xFF45454F), size: 22),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Pet Switcher (if multiple pets)
              if (pets.length > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: pets.map((pet) {
                        final isActive = pet.id == _activePetId;
                        return GestureDetector(
                          onTap: () => setState(() => _activePetId = pet.id),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive ? const Color(0xFFA8B5A0) : Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isActive ? Colors.transparent : const Color(0xFFE0E0E8),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _getPetIcon(pet.type),
                                  color: isActive ? const Color(0xFFFAF7F2) : const Color(0xFF2A2A35),
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  pet.name,
                                  style: context.textStyles.labelLarge?.copyWith(
                                    color: isActive ? const Color(0xFFFAF7F2) : const Color(0xFF2A2A35),
                                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

              // Streaks
              Row(
                children: [
                  _buildStreakStat(
                    context: context,
                    icon: Icons.local_fire_department_rounded,
                    iconColor: const Color(0xFFD4A5A5),
                    label: "Current Streak",
                    value: "$currentStreak Days",
                  ),
                  const SizedBox(width: 16),
                  _buildStreakStat(
                    context: context,
                    icon: Icons.stars_rounded,
                    iconColor: const Color(0xFFE8DCC4),
                    label: "Best Streak",
                    value: "$bestStreak Days",
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Calendar
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE0E0E8)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('MMMM yyyy').format(_currentWeekStart),
                          style: context.textStyles.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2A2A35),
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: _prevWeek,
                              icon: const Icon(Icons.chevron_left_rounded, color: Color(0xFF45454F)),
                            ),
                            IconButton(
                              onPressed: _nextWeek,
                              icon: const Icon(Icons.chevron_right_rounded, color: Color(0xFF45454F)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ["M", "T", "W", "T", "F", "S", "S"].map((day) {
                        return SizedBox(
                          width: 40,
                          child: Text(
                            day,
                            textAlign: TextAlign.center,
                            style: context.textStyles.labelSmall?.copyWith(color: Colors.grey.shade400),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(7, (index) {
                        final date = _currentWeekStart.add(Duration(days: index));
                        return _buildCalendarDay(context, date, activePet, storage);
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Recent Meals
              Text(
                "Recent Meals",
                style: context.textStyles.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2A2A35),
                ),
              ),
              const SizedBox(height: 16),

              if (recentDays.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE0E0E8)),
                  ),
                  child: Center(
                    child: Text(
                      "No feeding records yet.",
                      style: context.textStyles.bodyMedium?.copyWith(color: const Color(0xFF45454F)),
                    ),
                  ),
                )
              else
                ...recentDays.take(7).map((entry) {
                  final date = entry.key;
                  final count = entry.value;
                  final target = activePet?.mealsPerDay ?? 1;
                  final isComplete = count >= target;
                  final isToday = date.year == _today.year && date.month == _today.month && date.day == _today.day;
                  final dayLabel = isToday ? "Today" : DateFormat('EEEE').format(date);
                  final dateLabel = DateFormat('MMM d').format(date);

                  return _buildHistoryItem(
                    context,
                    title: dayLabel,
                    subtitle: "$dateLabel \u2022 $count ${count == 1 ? 'meal' : 'meals'}",
                    isSuccess: isComplete,
                    target: target,
                    count: count,
                  );
                }),

              const SizedBox(height: AppSpacing.xl),

              if (!isPremium)
                GestureDetector(
                  onTap: () => context.push('/paywall'),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8DCC4),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFD4C3A1)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFAF7F2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFA8B5A0)),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Unlock Full History",
                                style: context.textStyles.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2A2A35),
                                ),
                              ),
                              Text(
                                "Free version only shows last 30 days.",
                                style: context.textStyles.bodySmall?.copyWith(
                                  color: const Color(0xFF45454F),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF45454F)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakStat({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE0E0E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 18),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: context.textStyles.labelMedium?.copyWith(
                    color: const Color(0xFF45454F),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: context.textStyles.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2A2A35),
                fontSize: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarDay(BuildContext context, DateTime date, Pet? activePet, StorageService storage) {
    bool isToday = date.year == _today.year && date.month == _today.month && date.day == _today.day;
    bool isFuture = date.isAfter(_today);

    String status = "empty";
    if (activePet != null && !isFuture) {
      final dayCount = storage.getFeedingsForPetOnDate(activePet.id, date).length;
      if (dayCount >= activePet.mealsPerDay) {
        status = "complete";
      } else if (dayCount > 0) {
        status = "partial";
      } else if (!isToday) {
        status = "missed";
      } else {
        status = "incomplete";
      }
    }

    final isComplete = status == "complete";

    return Container(
      width: 40,
      height: 52,
      decoration: BoxDecoration(
        color: isComplete ? const Color(0xFFA8B5A0) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E8)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            DateFormat('E').format(date).substring(0, 3),
            style: context.textStyles.labelSmall?.copyWith(
              color: isComplete ? Colors.white : const Color(0xFF45454F),
            ),
          ),
          const SizedBox(height: 4),
          if (isComplete)
            const Icon(Icons.check_circle_rounded, size: 14, color: Colors.white)
          else if (status == "empty")
            Text(
              date.day.toString(),
              style: context.textStyles.bodySmall?.copyWith(color: Colors.grey.shade400),
            )
          else if (status == "partial")
            Text(
              date.day.toString(),
              style: context.textStyles.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFE8DCC4),
              ),
            )
          else
            Text(
              date.day.toString(),
              style: context.textStyles.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2A2A35),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool isSuccess,
    required int target,
    required int count,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E8)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F8),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(Icons.pets, color: Color(0xFF5B7C99), size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.textStyles.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2A2A35),
                  ),
                ),
                Text(
                  subtitle,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: const Color(0xFF45454F),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                isSuccess ? "Completed" : "$count/$target",
                style: context.textStyles.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isSuccess ? const Color(0xFFA8B5A0) : const Color(0xFF45454F),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: List.generate(target, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.fiber_manual_record,
                      size: 8,
                      color: i < count ? const Color(0xFFA8B5A0) : const Color(0xFFE0E0E8),
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
