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

import 'features/habits/model/habit_days.dart';
import 'features/habits/provider/habits_provider.dart';
import 'features/reminders/reminder_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(HabitAdapter());
  Hive.registerAdapter(SlipEventAdapter());
  await Hive.openBox<Habit>('habits');
  await Hive.openBox('settings');

  LicenseRegistry.addLicense(() async* {
    for (final font in ['gabarito', 'manrope']) {
      yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/OFL-$font.txt'));
    }
  });

  runApp(const ProviderScope(child: OutgrowApp()));
}

class OutgrowApp extends ConsumerStatefulWidget {
  const OutgrowApp({super.key});

  @override
  ConsumerState<OutgrowApp> createState() => _OutgrowAppState();
}

class _OutgrowAppState extends ConsumerState<OutgrowApp> {
  late final AppLifecycleListener _lifecycle;
  var _today = dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// The app may have been left open overnight, taken to another time zone, or
  /// had its notifications switched on or off in the phone's settings.
  void _onResume() {
    final today = dateOnly(DateTime.now());
    if (today != _today) {
      _today = today;
      ref.invalidate(habitsProvider);
    }
    ref.read(reminderProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(reminderProvider, (_, _) {}); // Keeps the reminder in step for as long as the app runs.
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
