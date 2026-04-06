import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:confetti/confetti.dart';
import 'package:uuid/uuid.dart';
import '../theme.dart';
import '../services/storage_service.dart';
import '../models/pet.dart';
import '../models/feeding.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  String? _activePetId;
  late ConfettiController _confettiController;
  late AnimationController _celebrationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 0.95), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.05), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(
        parent: _celebrationController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _celebrationController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good morning!";
    if (hour < 17) return "Good afternoon!";
    return "Good evening!";
  }

  IconData _getPetIcon(String type) {
    switch (type) {
      case 'Dog':
        return Icons.pets;
      case 'Cat':
        return Icons.auto_awesome;
      case 'Fish':
        return Icons.water_drop;
      case 'Bird':
        return Icons.flutter_dash;
      case 'Rabbit':
        return Icons.cruelty_free;
      default:
        return Icons.more_horiz;
    }
  }

  void _feedPet(Pet pet) async {
    final storage = context.read<StorageService>();
    final count = storage.getFeedingsCountToday(pet.id);

    if (count < pet.mealsPerDay) {
      final feeding = Feeding(
        id: const Uuid().v4(),
        petId: pet.id,
        timestamp: DateTime.now(),
      );
      await storage.addFeeding(feeding);

      // Check if this completes the day's feeding goal
      if (count + 1 >= pet.mealsPerDay) {
        _triggerCelebration();
      }

      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                "Meal ${count + 1} of ${pet.mealsPerDay} recorded for ${pet.name}"),
            action: SnackBarAction(
              label: "Undo",
              onPressed: () {
                storage.removeFeeding(feeding.id);
              },
            ),
          ),
        );
      }
    }
  }

  void _triggerCelebration() {
    _confettiController.play();
    _celebrationController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final pets = storage.pets;

    if (pets.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFFAF7F2),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pets_rounded,
                      size: 80, color: Color(0xFFA8B5A0)),
                  const SizedBox(height: 24),
                  Text(
                    "No pets yet!",
                    style: context.textStyles.headlineMedium?.copyWith(
                      color: const Color(0xFF2A2A35),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Add your first pet to start tracking their meals.",
                    style: context.textStyles.bodyLarge?.copyWith(
                      color: const Color(0xFF45454F),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => context.push('/setup_pet'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA8B5A0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(
                      "Add a Pet",
                      style: context.textStyles.titleMedium?.copyWith(
                        color: const Color(0xFFFAF7F2),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_activePetId == null || !pets.any((p) => p.id == _activePetId)) {
      _activePetId = pets.first.id;
    }

    final activePet = pets.firstWhere((p) => p.id == _activePetId);
    final fedCount = storage.getFeedingsCountToday(activePet.id);
    final target = activePet.mealsPerDay;
    final isDone = fedCount >= target;

    final streak =
        storage.getCurrentStreak(activePet.id, activePet.mealsPerDay);

    String lastFedStr = "Not yet";
    final todayFeedings = storage.getFeedingsForPetToday(activePet.id);
    if (todayFeedings.isNotEmpty) {
      todayFeedings.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      final last = todayFeedings.first.timestamp;
      lastFedStr =
          "${last.hour > 12 ? last.hour - 12 : last.hour == 0 ? 12 : last.hour}:${last.minute.toString().padLeft(2, '0')} ${last.hour >= 12 ? 'PM' : 'AM'}";
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getGreeting(),
                              style: context.textStyles.bodyMedium?.copyWith(
                                color: const Color(0xFF45454F),
                              ),
                            ),
                            Text(
                              "Pet Dashboard",
                              style:
                                  context.textStyles.headlineMedium?.copyWith(
                                color: const Color(0xFF2A2A35),
                                fontWeight: FontWeight.bold,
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
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8,
                                )
                              ],
                            ),
                            child: const Icon(Icons.settings_rounded,
                                color: Color(0xFF45454F)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Pet Switcher Tabs (horizontal scroll so pills never truncate)
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      itemCount: pets.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        if (index < pets.length) {
                          final pet = pets[index];
                          final isActive = pet.id == _activePetId;
                          return GestureDetector(
                            onTap: () => setState(() => _activePetId = pet.id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isActive ? const Color(0xFFA8B5A0) : Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isActive ? Colors.transparent : const Color(0xFFE0E0E8),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getPetIcon(pet.type),
                                    color: isActive ? const Color(0xFFFAF7F2) : const Color(0xFF2A2A35),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    pet.name,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.fade,
                                    style: context.textStyles.labelLarge?.copyWith(
                                      color: isActive ? const Color(0xFFFAF7F2) : const Color(0xFF2A2A35),
                                      fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        // Add Pet pill
                        return GestureDetector(
                          onTap: () {
                            if (!storage.isPremium) {
                              context.push('/paywall');
                            } else {
                              context.push('/setup_pet');
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8DCC4).withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add, size: 18, color: Color(0xFF45454F)),
                                if (!storage.isPremium) ...[
                                  const SizedBox(width: 4),
                                  const Icon(Icons.lock_outline, size: 14, color: Color(0xFF45454F)),
                                ]
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Chart Area
                  Container(
                    margin: const EdgeInsets.all(AppSpacing.xl),
                    height: 320,
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 280,
                            height: 280,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8DCC4)
                                  .withValues(alpha: 0.4),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(100),
                                topRight: Radius.circular(80),
                                bottomRight: Radius.circular(120),
                                bottomLeft: Radius.circular(90),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 220,
                            height: 220,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 0,
                                centerSpaceRadius: 85,
                                startDegreeOffset: -90,
                                sections: [
                                  if (fedCount > 0)
                                    PieChartSectionData(
                                      value: fedCount.toDouble(),
                                      color: const Color(0xFFA8B5A0),
                                      showTitle: false,
                                      radius: 16,
                                    ),
                                  if (target - fedCount > 0)
                                    PieChartSectionData(
                                      value: (target - fedCount).toDouble(),
                                      color: const Color(0xFFE0E0E0),
                                      showTitle: false,
                                      radius: 16,
                                    ),
                                ],
                              ),
                              swapAnimationDuration:
                                  const Duration(milliseconds: 800),
                              swapAnimationCurve: Curves.easeInOutBack,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.restaurant_rounded,
                                  size: 42, color: Color(0xFFA8B5A0)),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    "$fedCount",
                                    style: context.textStyles.headlineLarge
                                        ?.copyWith(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF2A2A35),
                                    ),
                                  ),
                                  Text(
                                    " / $target",
                                    style:
                                        context.textStyles.titleLarge?.copyWith(
                                      color: const Color(0xFF45454F),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                "Meals Today",
                                style: context.textStyles.labelLarge?.copyWith(
                                  color: const Color(0xFF45454F),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Stats & Action
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: Column(
                      children: [
                        if (isDone)
                          AnimatedBuilder(
                            animation: _scaleAnimation,
                            builder: (context, child) => Transform.scale(
                              scale: _scaleAnimation.value,
                              child: child,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              margin:
                                  const EdgeInsets.only(bottom: AppSpacing.lg),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFD4A5A5),
                                    Color(0xFFC49393)
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFD4A5A5)
                                        .withValues(alpha: 0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const _BouncingIcon(icon: Icons.celebration),
                                  const SizedBox(width: 8),
                                  Text(
                                    "${activePet.name} is all fed for today!",
                                    style:
                                        context.textStyles.bodyMedium?.copyWith(
                                      color: const Color(0xFFFAF7F2),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const _BouncingIcon(
                                      icon: Icons.stars_rounded),
                                ],
                              ),
                            ),
                          ),

                        // Feed Button
                        GestureDetector(
                          onTap: isDone ? null : () => _feedPet(activePet),
                          child: Container(
                            height: 80,
                            decoration: BoxDecoration(
                              color: isDone
                                  ? Colors.grey.shade400
                                  : const Color(0xFFA8B5A0),
                              borderRadius: BorderRadius.circular(32),
                              boxShadow: [
                                if (!isDone)
                                  BoxShadow(
                                    color: const Color(0xFFA8B5A0)
                                        .withValues(alpha: 0.4),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  )
                              ],
                            ),
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.fingerprint,
                                      color: Color(0xFFFAF7F2), size: 28),
                                  const SizedBox(width: 16),
                                  Text(
                                    isDone
                                        ? "All Done"
                                        : "I Fed ${activePet.name}",
                                    style:
                                        context.textStyles.titleLarge?.copyWith(
                                      color: const Color(0xFFFAF7F2),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.lg),

                        Row(
                          children: [
                            _buildStatBox(
                                context, "Current Streak", "$streak Days"),
                            const SizedBox(width: 16),
                            _buildStatBox(context, "Last Fed", lastFedStr),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // History link
                  GestureDetector(
                    onTap: () => context.push('/history'),
                    child: Container(
                      margin: const EdgeInsets.all(AppSpacing.lg),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFE0E0E8)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFAF7F2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.calendar_today_rounded,
                                    color: Color(0xFFA8B5A0), size: 20),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Feeding History",
                                    style:
                                        context.textStyles.titleSmall?.copyWith(
                                      color: const Color(0xFF2A2A35),
                                    ),
                                  ),
                                  Text(
                                    "View ${storage.isPremium ? 'all' : 'last 30'} days",
                                    style:
                                        context.textStyles.labelSmall?.copyWith(
                                      color: const Color(0xFF45454F),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              color: Color(0xFF45454F)),
                        ],
                      ),
                    ),
                  ),

                  // Footer
                  if (!storage.isPremium)
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("Made with ",
                              style: context.textStyles.labelSmall
                                  ?.copyWith(color: Colors.grey.shade500)),
                          const Icon(Icons.favorite,
                              size: 12, color: Color(0xFFD4A5A5)),
                          Text(" for pet parents",
                              style: context.textStyles.labelSmall
                                  ?.copyWith(color: Colors.grey.shade500)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Confetti overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2, // downward
              maxBlastForce: 5,
              minBlastForce: 2,
              emissionFrequency: 0.05,
              numberOfParticles: 25,
              gravity: 0.2,
              shouldLoop: false,
              colors: const [
                Color(0xFFA8B5A0),
                Color(0xFFD4A5A5),
                Color(0xFFE8DCC4),
                Color(0xFFFFD700),
                Color(0xFFFF6B6B),
                Color(0xFF4ECDC4),
              ],
              createParticlePath: (size) {
                final path = Path();
                // Create star-shaped particles
                path.addPolygon([
                  Offset(size.width / 2, 0),
                  Offset(size.width * 0.6, size.height * 0.35),
                  Offset(size.width, size.height * 0.35),
                  Offset(size.width * 0.7, size.height * 0.55),
                  Offset(size.width * 0.8, size.height),
                  Offset(size.width / 2, size.height * 0.7),
                  Offset(size.width * 0.2, size.height),
                  Offset(size.width * 0.3, size.height * 0.55),
                  Offset(0, size.height * 0.35),
                  Offset(size.width * 0.4, size.height * 0.35),
                ], true);
                return path;
              },
            ),
          ),
        ],
      ),
      floatingActionButton: storage.isPremium
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push('/paywall'),
              backgroundColor: const Color(0xFFD4A5A5),
              icon: const Icon(Icons.stars, color: Color(0xFFFAF7F2)),
              label: Text("Go Premium",
                  style: context.textStyles.labelLarge
                      ?.copyWith(color: const Color(0xFFFAF7F2))),
            ),
    );
  }

  Widget _buildStatBox(BuildContext context, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E0E8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: context.textStyles.labelSmall?.copyWith(
                color: const Color(0xFF45454F),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: context.textStyles.titleMedium?.copyWith(
                color: const Color(0xFF2A2A35),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BouncingIcon extends StatefulWidget {
  final IconData icon;
  const _BouncingIcon({required this.icon});

  @override
  State<_BouncingIcon> createState() => _BouncingIconState();
}

class _BouncingIconState extends State<_BouncingIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: -3, end: 3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _animation.value),
        child: Icon(widget.icon, color: const Color(0xFFFAF7F2)),
      ),
    );
  }
}
