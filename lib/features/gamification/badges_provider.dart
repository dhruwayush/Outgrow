import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

class Badge {
  final String id;
  final String name;
  final String description;
  final IconData icon;

  const Badge({
    required this.id, 
    required this.name, 
    required this.description, 
    required this.icon,
  });
}

const List<Badge> allBadges = [
  Badge(
    id: 'first_step',
    name: 'First Step',
    description: 'Log one clean day',
    icon: Icons.directions_walk,
  ),
  Badge(
    id: 'week_warrior',
    name: 'Week Warrior',
    description: 'Reach seven clean days in a row',
    icon: Icons.local_fire_department,
  ),
  Badge(
    id: 'urge_surfer',
    name: 'Urge Surfer',
    description: 'Ride out an urge',
    icon: Icons.surfing,
  ),
  Badge(
    id: 'honest_tracker',
    name: 'Honest Tracker',
    description: 'Log a slip instead of hiding it',
    icon: Icons.favorite,
  ),
];

// Using Notifier (Riverpod 2.0)
class BadgesNotifier extends Notifier<List<String>> {
  late Box _box;

  @override
  List<String> build() {
    _box = Hive.box('settings');
    return List<String>.from(_box.get('unlocked_badges', defaultValue: <String>[]));
  }

  Future<void> unlock(String badgeId) async {
    if (!state.contains(badgeId)) {
      final newState = [...state, badgeId];
      state = newState;
      await _box.put('unlocked_badges', newState);
    }
  }
  
  bool isUnlocked(String badgeId) => state.contains(badgeId);
}

final badgesProvider = NotifierProvider<BadgesNotifier, List<String>>(BadgesNotifier.new);
