import 'package:flutter/material.dart';

/// The kinds of habit a person can pick, with one icon and label each, so the
/// create, home and detail screens never disagree.
enum HabitCategory {
  smoking('smoking', 'Smoking', Icons.smoke_free),
  alcohol('alcohol', 'Alcohol', Icons.no_drinks),
  sugar('sugar', 'Sugar', Icons.icecream_outlined),
  socialMedia('social_media', 'Social media', Icons.phonelink_off),
  gaming('gaming', 'Gaming', Icons.sports_esports_outlined),
  shopping('shopping', 'Shopping', Icons.shopping_bag_outlined),
  junkFood('junk_food', 'Junk food', Icons.no_food_outlined),
  nailBiting('nail_biting', 'Nail biting', Icons.back_hand_outlined),
  gambling('gambling', 'Gambling', Icons.casino_outlined),
  procrastination('procrastination', 'Procrastination', Icons.timer_off_outlined),
  lateNight('late_night', 'Late nights', Icons.bedtime_outlined),
  other('other', 'Something else', Icons.spa_outlined);

  /// Stored in Hive. Never rename.
  final String key;
  final String label;
  final IconData icon;

  const HabitCategory(this.key, this.label, this.icon);

  static HabitCategory fromKey(String key) {
    if (key == 'instagram') return socialMedia; // Key used by early versions.
    return values.firstWhere((c) => c.key == key, orElse: () => other);
  }
}
