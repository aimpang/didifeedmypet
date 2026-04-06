import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../theme.dart';
import '../../services/storage_service.dart';
import '../../models/pet.dart';

class ScheduleScreen extends StatefulWidget {
  final String name;
  final String type;

  const ScheduleScreen({
    super.key,
    required this.name,
    required this.type,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static List<TimeOfDay> _defaultTimesForCount(int count) {
    switch (count) {
      case 1: return [const TimeOfDay(hour: 8, minute: 0)];
      case 2: return [const TimeOfDay(hour: 8, minute: 0), const TimeOfDay(hour: 18, minute: 0)];
      case 3: return [const TimeOfDay(hour: 8, minute: 0), const TimeOfDay(hour: 12, minute: 0), const TimeOfDay(hour: 18, minute: 0)];
      default: return [const TimeOfDay(hour: 8, minute: 0)];
    }
  }

  int _selectedMeals = 2;
  late List<TimeOfDay> _selectedTimes;

  @override
  void initState() {
    super.initState();
    _selectedTimes = _defaultTimesForCount(_selectedMeals);
  }

  Future<void> _selectTime(BuildContext context, int index) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTimes[index],
    );
    if (picked != null) {
      setState(() {
        _selectedTimes[index] = picked;
      });
    }
  }

  Future<void> _finishSetup() async {
    final storage = context.read<StorageService>();
    final isAddingPet = storage.hasCompletedOnboarding;

    final reminderTimes = _selectedTimes
        .map((t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}')
        .toList();

    final newPet = Pet(
      id: const Uuid().v4(),
      name: widget.name,
      type: widget.type,
      mealsPerDay: _selectedMeals,
      reminderTimes: reminderTimes,
      createdAt: DateTime.now(),
    );

    await storage.savePet(newPet);

    if (!isAddingPet) {
      await storage.setHasCompletedOnboarding(true);
    }

    if (mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress bar
              Row(
                children: [
                  Expanded(child: Container(height: 6, decoration: BoxDecoration(color: const Color(0xFFA8B5A0), borderRadius: BorderRadius.circular(999)))),
                  const SizedBox(width: 8),
                  Expanded(child: Container(height: 6, decoration: BoxDecoration(color: const Color(0xFFA8B5A0), borderRadius: BorderRadius.circular(999)))),
                  const SizedBox(width: 8),
                  Expanded(child: Container(height: 6, decoration: BoxDecoration(color: const Color(0xFFA8B5A0), borderRadius: BorderRadius.circular(999)))),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                "How many times a day?",
                style: context.textStyles.headlineLarge?.copyWith(
                  color: const Color(0xFF2A2A35),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                "Most pets thrive on a consistent routine. Choose how many meals ${widget.name} gets daily.",
                style: context.textStyles.bodyLarge?.copyWith(
                  color: const Color(0xFF45454F),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Row(
                children: [
                  _buildFrequencyCard(1, "Meal"),
                  const SizedBox(width: 16),
                  _buildFrequencyCard(2, "Meals"),
                  const SizedBox(width: 16),
                  _buildFrequencyCard(3, "Meals"),
                ],
              ),

              const SizedBox(height: AppSpacing.xl),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.notifications_active_rounded, color: Color(0xFFD4A5A5), size: 24),
                        const SizedBox(width: 8),
                        Text(
                          "Reminder Times",
                          style: context.textStyles.titleMedium?.copyWith(
                            color: const Color(0xFF2A2A35),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "We'll send a gentle nudge to make sure your friend is fed.",
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: const Color(0xFF45454F),
                      ),
                    ),
                    ...List.generate(_selectedMeals, (index) {
                      final time = _selectedTimes[index];
                      String hourText = time.hourOfPeriod.toString();
                      if (hourText == '0') hourText = '12';
                      hourText = hourText.padLeft(2, '0');
                      final minuteText = time.minute.toString().padLeft(2, '0');
                      final periodText = time.period == DayPeriod.am ? 'AM' : 'PM';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Divider(color: Color(0xFFE0E0E8)),
                          ),
                          if (_selectedMeals > 1)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                "Meal ${index + 1}",
                                style: context.textStyles.labelLarge?.copyWith(
                                  color: const Color(0xFF45454F),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          GestureDetector(
                            onTap: () => _selectTime(context, index),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFAF7F2),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE0E0E8)),
                                  ),
                                  child: Text(
                                    hourText,
                                    style: context.textStyles.headlineSmall?.copyWith(
                                      color: const Color(0xFF2A2A35),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  ":",
                                  style: context.textStyles.headlineSmall?.copyWith(
                                    color: const Color(0xFF45454F),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFAF7F2),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE0E0E8)),
                                  ),
                                  child: Text(
                                    minuteText,
                                    style: context.textStyles.headlineSmall?.copyWith(
                                      color: const Color(0xFF2A2A35),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8DCC4),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    periodText,
                                    style: context.textStyles.titleMedium?.copyWith(
                                      color: const Color(0xFF2A2A35),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              ElevatedButton(
                onPressed: _finishSetup,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA8B5A0),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Finish Setup",
                      style: context.textStyles.titleMedium?.copyWith(
                        color: const Color(0xFFFAF7F2),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.check_circle_outline_rounded, color: Color(0xFFFAF7F2), size: 22),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    "Stored locally on your device",
                    style: context.textStyles.labelSmall?.copyWith(color: Colors.grey.shade500),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFrequencyCard(int count, String label) {
    final isSelected = _selectedMeals == count;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (count == 3) {
            final isPremium = context.read<StorageService>().isPremium;
            if (!isPremium) {
              context.push('/paywall');
              return;
            }
          }
          setState(() {
            _selectedMeals = count;
            // Reset to sensible defaults for the new meal count
            _selectedTimes = _defaultTimesForCount(count);
          });
        },
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFA8B5A0) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFFA8B5A0) : const Color(0xFFE0E0E8),
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Text(
                count.toString(),
                style: context.textStyles.headlineMedium?.copyWith(
                  color: isSelected ? const Color(0xFFFAF7F2) : const Color(0xFF2A2A35),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: context.textStyles.labelMedium?.copyWith(
                  color: isSelected ? const Color(0xFFFAF7F2) : const Color(0xFF45454F),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
