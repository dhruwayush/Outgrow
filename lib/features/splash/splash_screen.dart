import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/growth_ring.dart';
import '../habits/model/habit_days.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static final _fullRing = List.filled(GrowthRing.slots, DayMark.clean);

  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    // Just long enough for the ring to finish growing.
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    final onboarded = Hive.box('settings').get('onboarding_seen', defaultValue: false) as bool;
    context.go(onboarded ? '/' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GrowthRing(
          marks: _fullRing,
          size: 240,
          growIn: true,
          child: Text('Outgrow', style: context.text.headlineLarge, textScaler: TextScaler.noScaling),
        ),
      ),
    );
  }
}
