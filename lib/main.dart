import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/router/router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'features/habits/model/habit.dart';
import 'features/habits/model/slip_event.dart';

import 'core/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(HabitAdapter());
  Hive.registerAdapter(SlipEventAdapter());
  final habits = await Hive.openBox<Habit>('habits');
  await Hive.openBox('settings');

  LicenseRegistry.addLicense(() async* {
    for (final font in ['gabarito', 'manrope']) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/OFL-$font.txt'));
    }
  });

  runApp(const ProviderScope(child: OutgrowApp()));

  // After the first frame, so a permission prompt never holds up launch. New
  // people are asked when they add their first habit.
  if (habits.isNotEmpty) NotificationService().enableDailyReminder();
}

class OutgrowApp extends ConsumerWidget {
  const OutgrowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeProvider);
    
    return MaterialApp.router(
      title: 'Outgrow',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      // Pages without an app bar still need status bar icons that show up.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: Theme.of(context).brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: child!,
      ),
    );
  }
}
