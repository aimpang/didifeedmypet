import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../services/subscription_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String _androidPackageName = 'com.mycompany.didifeedmypet';

  Future<void> _showPremiumRequiredSheet(BuildContext context) async {
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFAF7F2),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.xl,
            right: AppSpacing.xl,
            top: AppSpacing.xl,
            bottom: AppSpacing.xl + MediaQuery.of(sheetContext).padding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD1DC),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.lock_rounded, color: Color(0xFF2A2A35)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Premium feature',
                      style: context.textStyles.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF2A2A35)),
                    ),
                  ),
                  IconButton(
                    onPressed: () => sheetContext.pop(),
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF45454F)),
                    style: IconButton.styleFrom(backgroundColor: Colors.white, shape: const CircleBorder()),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Adding more pets is available with Premium. Upgrade to track multiple pets in one place.',
                style: context.textStyles.bodyMedium?.copyWith(color: const Color(0xFF45454F), height: 1.35),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: () {
                  sheetContext.pop();
                  context.push('/paywall');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE6E6FA),
                  foregroundColor: const Color(0xFF2D2D4A),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.workspace_premium_rounded, size: 18),
                    const SizedBox(width: 8),
                    Text('Upgrade to Premium', style: context.textStyles.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => sheetContext.pop(),
                style: TextButton.styleFrom(foregroundColor: const Color(0xFF5B7C99)),
                child: Text('Not now', style: context.textStyles.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTime(String timeStr) {
    final parts = timeStr.split(':');
    if (parts.length != 2) return timeStr;
    final hour = int.tryParse(parts[0]) ?? 8;
    final minute = int.tryParse(parts[1]) ?? 0;
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final period = hour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  String _formatReminderTimes(List<String> times) {
    if (times.isEmpty) return 'Not set';
    return times.map(_formatTime).join(', ');
  }

  Future<void> _pickReminderTimes(BuildContext context, StorageService storage) async {
    final pets = storage.pets;
    if (pets.isEmpty) return;
    final pet = pets.first;
    final times = List<String>.from(pet.reminderTimes);

    if (times.isEmpty) {
      // No times set — show a single time picker
      final picked = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 8, minute: 0),
      );
      if (picked == null || !context.mounted) return;
      final timeStr = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      final notificationService = context.read<NotificationService>();
      for (final p in pets) {
        final updated = p.copyWith(reminderTimes: [timeStr]);
        await storage.savePet(updated);
        if (storage.notificationsEnabled) {
          await notificationService.scheduleDailyReminder(updated);
        }
      }
      return;
    }

    if (times.length == 1) {
      // Single time — show time picker directly
      final parts = times[0].split(':');
      final initial = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 8,
        minute: int.tryParse(parts[1]) ?? 0,
      );
      final picked = await showTimePicker(
        context: context,
        initialTime: initial,
      );
      if (picked == null || !context.mounted) return;
      final timeStr = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      final notificationService = context.read<NotificationService>();
      for (final p in pets) {
        final updated = p.copyWith(reminderTimes: [timeStr]);
        await storage.savePet(updated);
        if (storage.notificationsEnabled) {
          await notificationService.scheduleDailyReminder(updated);
        }
      }
      return;
    }

    // Multiple times — show bottom sheet
    if (!context.mounted) return;
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      backgroundColor: const Color(0xFFFAF7F2),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return _ReminderTimesSheet(initialTimes: times, formatTime: _formatTime);
      },
    );

    if (result == null || !context.mounted) return;
    final notificationService = context.read<NotificationService>();
    for (final p in pets) {
      final updated = p.copyWith(reminderTimes: result);
      await storage.savePet(updated);
      if (storage.notificationsEnabled) {
        await notificationService.cancelReminders(updated);
        await notificationService.scheduleDailyReminder(updated);
      }
    }
  }

  Future<void> _toggleNotifications(
    bool value,
    StorageService storage,
    NotificationService notificationService,
  ) async {
    await storage.setNotificationsEnabled(value);
    if (value) {
      for (final pet in storage.pets) {
        await notificationService.scheduleDailyReminder(pet);
      }
    }
  }

  Future<void> _confirmClearHistory(BuildContext context, StorageService storage) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Clear History?"),
        content: const Text("This will permanently delete all feeding logs. This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFFFADAD)),
            child: const Text("Clear"),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await storage.clearHistory();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("History cleared.")),
        );
      }
    }
  }

  Future<void> _launchUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(
      uri,
      mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
      webOnlyWindowName: kIsWeb ? '_blank' : null,
    );
    if (!ok) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open link.')),
        );
      }
    }
  }

  Future<void> _launchPlayStoreListing(BuildContext context) async {
    final deepLink = Uri.parse('market://details?id=$_androidPackageName');
    final webLink = Uri.parse('https://play.google.com/store/apps/details?id=$_androidPackageName');

    // In Dreamflow preview (web), always open the web listing in a new tab.
    if (kIsWeb) {
      final ok = await launchUrl(webLink, mode: LaunchMode.platformDefault, webOnlyWindowName: '_blank');
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open Play Store link.')));
      }
      return;
    }

    try {
      final ok = await launchUrl(deepLink, mode: LaunchMode.externalApplication);
      if (ok) return;
    } catch (e) {
      debugPrint('Failed to open Play Store deep link: $e');
    }
    await _launchUrl(context, webLink.toString());
  }

  @override
  Widget build(BuildContext context) {
    final storage = context.watch<StorageService>();
    final isPremium = storage.isPremium;
    final notificationsEnabled = storage.notificationsEnabled;
    final notificationService = context.read<NotificationService>();

    final pets = storage.pets;
    final reminderTimes = pets.isNotEmpty ? pets.first.reminderTimes : <String>[];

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
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2A2A35)),
                  ),
                  Text(
                    "Settings",
                    style: context.textStyles.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2A2A35),
                    ),
                  ),
                  const SizedBox(width: 48), // balance back button
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              if (isPremium)
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.xl),
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFA8B5A0), Color(0xFFFAF7F2)],
                    ),
                    border: Border.all(color: const Color(0xFFA8B5A0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Premium Member",
                              style: context.textStyles.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2A2A35),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "You've unlocked all features for your furry friends.",
                              style: context.textStyles.bodySmall?.copyWith(
                                color: const Color(0xFF45454F),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF7F2),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFA8B5A0), width: 2),
                        ),
                        child: const Icon(Icons.stars_rounded, color: Color(0xFFA8B5A0), size: 28),
                      ),
                    ],
                  ),
                ),

              // NOTIFICATIONS
              _buildSettingsGroup(
                context,
                title: "NOTIFICATIONS",
                children: [
                  _buildSettingsItem(
                    context,
                    icon: Icons.notifications_active_rounded,
                    label: "Daily Reminders",
                    subtitle: "Get notified at feeding times",
                    trailing: Switch(
                      value: notificationsEnabled,
                      onChanged: (v) => _toggleNotifications(v, storage, notificationService),
                      thumbColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) return const Color(0xFF5B7C99);
                        return null;
                      }),
                    ),
                  ),
                  const Divider(color: Color(0xFFE0E0E8), indent: 56, height: 1),
                  _buildSettingsItem(
                    context,
                    icon: Icons.schedule_rounded,
                    label: "Reminder Times",
                    subtitle: "Currently set to ${_formatReminderTimes(reminderTimes)}",
                    trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
                    onTap: () => _pickReminderTimes(context, storage),
                  ),
                  const Divider(color: Color(0xFFE0E0E8), indent: 56, height: 1),
                  _buildSettingsItem(
                    context,
                    icon: Icons.notification_add_rounded,
                    label: 'Send Test Notification',
                    subtitle: kIsWeb
                        ? 'Not available in Dreamflow web preview'
                        : 'Sends an instant local notification to this device',
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: kIsWeb ? Colors.grey.withValues(alpha: 0.4) : Colors.grey,
                      size: 20,
                    ),
                    onTap: kIsWeb
                        ? null
                        : () async {
                            final petName = pets.isNotEmpty ? pets.first.name : null;
                            final ok = await notificationService.showTestNotification(petName: petName);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'Test notification sent. Check your notification shade.'
                                      : 'Could not send a test notification. Check permissions.',
                                ),
                              ),
                            );
                          },
                  ),
                ],
              ),

              // APP & DATA
              _buildSettingsGroup(
                context,
                title: "APP & DATA",
                children: [
                  _buildSettingsItem(
                    context,
                    icon: Icons.pets_rounded,
                    label: "Manage Pets",
                    subtitle: isPremium ? null : 'Premium required to add more pets',
                    trailing: isPremium
                        ? const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20)
                        : const Icon(Icons.lock_outline_rounded, color: Color(0xFF45454F), size: 20),
                    onTap: () {
                      final canManagePets = isPremium || storage.pets.isEmpty;
                      if (canManagePets) {
                        context.push('/setup_pet');
                      } else {
                        _showPremiumRequiredSheet(context);
                      }
                    },
                  ),
                  const Divider(color: Color(0xFFE0E0E8), indent: 56, height: 1),
                  _buildSettingsItem(
                    context,
                    icon: Icons.history_rounded,
                    label: "Clear History",
                    subtitle: "Reset all feeding logs",
                    trailing: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFFADAD), size: 20),
                    onTap: () => _confirmClearHistory(context, storage),
                  ),
                ],
              ),

              // SUPPORT
              _buildSettingsGroup(
                context,
                title: "SUPPORT",
                children: [
                  _buildSettingsItem(
                    context,
                    icon: Icons.favorite_outline_rounded,
                    label: "Rate the App",
                    trailing: const Icon(Icons.open_in_new_rounded, color: Colors.grey, size: 18),
                    onTap: () => _launchPlayStoreListing(context),
                  ),
                  const Divider(color: Color(0xFFE0E0E8), indent: 56, height: 1),
                  _buildSettingsItem(
                    context,
                    icon: Icons.mail_outline_rounded,
                    label: "Contact Support",
                    trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
                    onTap: () => _launchUrl(
                      context,
                      'mailto:aimpang8730@gmail.com?subject=Support%20Request',
                    ),
                  ),
                  const Divider(color: Color(0xFFE0E0E8), indent: 56, height: 1),
                  _buildSettingsItem(
                    context,
                    icon: Icons.policy_outlined,
                    label: "Legal",
                    trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
                    onTap: () => context.push('/legal'),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.xl),
              Center(
                child: Column(
                  children: [
                    Text(
                      "Did I Feed My Pet Today?",
                      style: context.textStyles.bodySmall?.copyWith(color: const Color(0xFF45454F)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Version 1.0.4 (Build 42)",
                      style: context.textStyles.labelSmall?.copyWith(color: Colors.grey),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.favorite_rounded, color: Color(0xFFD4A5A5), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          "Made for pet parents",
                          style: context.textStyles.labelSmall?.copyWith(color: const Color(0xFF45454F)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(BuildContext context, {required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 4),
          child: Text(
            title,
            style: context.textStyles.labelLarge?.copyWith(
              color: const Color(0xFF45454F),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.xl),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE0E0E8)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    String? subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF5B7C99), size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: context.textStyles.bodyLarge?.copyWith(
                      color: const Color(0xFF2A2A35),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: context.textStyles.bodySmall?.copyWith(
                        color: const Color(0xFF45454F),
                      ),
                    ),
                  ]
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _ReminderTimesSheet extends StatefulWidget {
  final List<String> initialTimes;
  final String Function(String) formatTime;

  const _ReminderTimesSheet({required this.initialTimes, required this.formatTime});

  @override
  State<_ReminderTimesSheet> createState() => _ReminderTimesSheetState();
}

class _ReminderTimesSheetState extends State<_ReminderTimesSheet> {
  late List<String> _times;

  @override
  void initState() {
    super.initState();
    _times = List.from(widget.initialTimes);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Edit Reminder Times",
            style: context.textStyles.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2A2A35),
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(_times.length, (i) {
            return ListTile(
              leading: const Icon(Icons.schedule_rounded, color: Color(0xFF5B7C99)),
              title: Text("Meal ${i + 1}"),
              subtitle: Text(widget.formatTime(_times[i])),
              trailing: const Icon(Icons.edit_rounded, color: Colors.grey, size: 20),
              onTap: () async {
                final parts = _times[i].split(':');
                final initial = TimeOfDay(
                  hour: int.tryParse(parts[0]) ?? 8,
                  minute: int.tryParse(parts[1]) ?? 0,
                );
                final picked = await showTimePicker(
                  context: context,
                  initialTime: initial,
                );
                if (picked != null) {
                  setState(() {
                    _times[i] = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                  });
                }
              },
            );
          }),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, _times),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA8B5A0),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              "Save",
              style: context.textStyles.titleMedium?.copyWith(
                color: const Color(0xFFFAF7F2),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
