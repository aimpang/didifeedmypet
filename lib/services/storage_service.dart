import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pet.dart';
import '../models/feeding.dart';

class StorageService extends ChangeNotifier {
  static const String _petsKey = 'pets_v1';
  static const String _feedingsKey = 'feedings_v1';
  static const String _hasCompletedOnboardingKey = 'has_completed_onboarding';
  static const String _isPremiumKey = 'is_premium';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _webPreviewResetDoneKey = 'web_preview_reset_done_v1';

  late SharedPreferences _prefs;
  List<Pet> _pets = [];
  List<Feeding> _feedings = [];
  bool _hasCompletedOnboarding = false;
  bool _isPremium = false;
  bool _notificationsEnabled = true;
  bool _initialized = false;

  List<Pet> get pets => _pets;
  List<Feeding> get feedings => _feedings;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isPremium => _isPremium;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get initialized => _initialized;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _loadData();
      _initialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing StorageService: $e');
      _initialized = true; // Allow app to proceed even if storage fails
      notifyListeners();
    }
  }

  /// Resets local app data for the Dreamflow **web preview** so you can test
  /// onboarding end-to-end with a clean slate.
  ///
  /// This is intentionally a *one-time* reset (guarded by a stored flag) to
  /// avoid wiping user progress on every hot reload.
  Future<void> resetWebPreviewUserIfNeeded() async {
    if (!kIsWeb) return;

    try {
      final alreadyReset = _prefs.getBool(_webPreviewResetDoneKey) ?? false;
      if (alreadyReset) return;

      await _prefs.remove(_petsKey);
      await _prefs.remove(_feedingsKey);
      await _prefs.remove(_hasCompletedOnboardingKey);
      await _prefs.remove(_isPremiumKey);
      await _prefs.remove(_notificationsEnabledKey);

      _pets = [];
      _feedings = [];
      _hasCompletedOnboarding = false;
      _isPremium = false;
      _notificationsEnabled = true;

      await _prefs.setBool(_webPreviewResetDoneKey, true);
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to reset web preview user: $e');
    }
  }

  void _loadData() {
    _hasCompletedOnboarding = _prefs.getBool(_hasCompletedOnboardingKey) ?? false;
    _isPremium = _prefs.getBool(_isPremiumKey) ?? false;
    _notificationsEnabled = _prefs.getBool(_notificationsEnabledKey) ?? true;

    try {
      final petsJson = _prefs.getStringList(_petsKey) ?? [];
      _pets = petsJson.map((e) => Pet.fromJson(jsonDecode(e))).toList();
    } catch (e) {
      debugPrint('Failed to load pets: $e');
      _pets = [];
    }

    try {
      final feedingsJson = _prefs.getStringList(_feedingsKey) ?? [];
      _feedings = feedingsJson.map((e) => Feeding.fromJson(jsonDecode(e))).toList();
    } catch (e) {
      debugPrint('Failed to load feedings: $e');
      _feedings = [];
    }
  }

  Future<void> savePet(Pet pet) async {
    final existingIndex = _pets.indexWhere((p) => p.id == pet.id);
    if (existingIndex >= 0) {
      _pets[existingIndex] = pet;
    } else {
      _pets.add(pet);
    }
    await _savePets();
    notifyListeners();
  }

  Future<void> _savePets() async {
    final petsJson = _pets.map((p) => jsonEncode(p.toJson())).toList();
    await _prefs.setStringList(_petsKey, petsJson);
  }

  Future<void> addFeeding(Feeding feeding) async {
    _feedings.add(feeding);
    await _saveFeedings();
    notifyListeners();
  }

  Future<void> _saveFeedings() async {
    final feedingsJson = _feedings.map((f) => jsonEncode(f.toJson())).toList();
    await _prefs.setStringList(_feedingsKey, feedingsJson);
  }

  List<Feeding> getFeedingsForPet(String petId) {
    return _feedings.where((f) => f.petId == petId).toList();
  }

  List<Feeding> getFeedingsForPetToday(String petId) {
    final now = DateTime.now();
    return _feedings.where((f) {
      return f.petId == petId &&
          f.timestamp.year == now.year &&
          f.timestamp.month == now.month &&
          f.timestamp.day == now.day;
    }).toList();
  }

  int getFeedingsCountToday(String petId) {
    return getFeedingsForPetToday(petId).length;
  }

  Future<void> setHasCompletedOnboarding(bool value) async {
    _hasCompletedOnboarding = value;
    await _prefs.setBool(_hasCompletedOnboardingKey, value);
    notifyListeners();
  }

  Future<void> setPremium(bool value) async {
    _isPremium = value;
    await _prefs.setBool(_isPremiumKey, value);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _prefs.setBool(_notificationsEnabledKey, value);
    notifyListeners();
  }

  Future<void> removeFeeding(String feedingId) async {
    _feedings.removeWhere((f) => f.id == feedingId);
    await _saveFeedings();
    notifyListeners();
  }

  Future<void> removePet(String petId) async {
    _pets.removeWhere((p) => p.id == petId);
    _feedings.removeWhere((f) => f.petId == petId);
    await _savePets();
    await _saveFeedings();
    notifyListeners();
  }

  List<Feeding> getFeedingsForPetOnDate(String petId, DateTime date) {
    return _feedings.where((f) {
      return f.petId == petId &&
          f.timestamp.year == date.year &&
          f.timestamp.month == date.month &&
          f.timestamp.day == date.day;
    }).toList();
  }

  int getCurrentStreak(String petId, int mealsPerDay) {
    int streak = 0;
    var date = DateTime.now();
    // Check today first — if not complete yet, start from yesterday
    final todayCount = getFeedingsForPetOnDate(petId, date).length;
    if (todayCount < mealsPerDay) {
      date = date.subtract(const Duration(days: 1));
    }
    while (true) {
      final count = getFeedingsForPetOnDate(petId, date).length;
      if (count >= mealsPerDay) {
        streak++;
        date = date.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  int getBestStreak(String petId, int mealsPerDay) {
    final petFeedings = getFeedingsForPet(petId);
    if (petFeedings.isEmpty) return 0;

    petFeedings.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final firstDate = petFeedings.first.timestamp;
    final now = DateTime.now();

    int best = 0;
    int current = 0;
    var date = DateTime(firstDate.year, firstDate.month, firstDate.day);
    final end = DateTime(now.year, now.month, now.day);

    while (!date.isAfter(end)) {
      final count = getFeedingsForPetOnDate(petId, date).length;
      if (count >= mealsPerDay) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
      date = date.add(const Duration(days: 1));
    }
    return best;
  }

  Future<void> clearHistory() async {
    _feedings.clear();
    await _saveFeedings();
    notifyListeners();
  }
}
