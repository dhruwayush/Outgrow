import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/theme/theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/page_body.dart';
import '../../core/services/notification_service.dart';
import '../backup/backup_actions.dart';
import '../gamification/badges_provider.dart';
import '../reminders/reminder_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(badgesProvider);

    return PageBody(
      children: [
        Semantics(header: true, child: Text('Settings', style: context.text.headlineLarge)),
        const SizedBox(height: 24),
        if (ref.watch(notificationServiceProvider).isSupported) ...[
          Text('Daily reminder', style: context.text.titleMedium),
          const SizedBox(height: 12),
          const _ReminderCard(),
          const SizedBox(height: 32),
        ],
        Text('Your data', style: context.text.titleMedium),
        const SizedBox(height: 12),
        const _BackupCard(),
        const SizedBox(height: 32),
        Text('Appearance', style: context.text.titleMedium),
        const SizedBox(height: 12),
        SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            minimumSize: const Size(0, 48),
            backgroundColor: context.colors.surfaceContainerLowest,
            side: BorderSide(color: context.colors.outlineVariant),
            textStyle: context.text.labelLarge,
          ),
          segments: const [
            ButtonSegment(value: ThemeMode.system, label: FittedBox(fit: BoxFit.scaleDown, child: Text('System'))),
            ButtonSegment(value: ThemeMode.light, label: FittedBox(fit: BoxFit.scaleDown, child: Text('Light'))),
            ButtonSegment(value: ThemeMode.dark, label: FittedBox(fit: BoxFit.scaleDown, child: Text('Dark'))),
          ],
          selected: {ref.watch(themeProvider)},
          onSelectionChanged: (choice) => ref.read(themeProvider.notifier).setMode(choice.first),
        ),
        const SizedBox(height: 32),
        Text('Milestones', style: context.text.titleMedium),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              for (final (i, badge) in allBadges.indexed) ...[
                if (i > 0) const Divider(indent: 72, endIndent: 16),
                _BadgeRow(badge: badge, unlocked: unlocked.contains(badge.id)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 40),
        Text('Fall. Reset. Continue.', style: context.text.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(
          'Outgrow 1.1.0 · Made with ❤️ by Dhruwayush',
          style: context.text.bodySmall,
          textAlign: TextAlign.center,
        ),
        Center(
          child: TextButton(
            onPressed: () => showLicensePage(context: context, applicationName: 'Outgrow'),
            child: const Text('Open-source licences'),
          ),
        ),
      ],
    );
  }
}

class _ReminderCard extends ConsumerWidget {
  const _ReminderCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminder = ref.watch(reminderProvider);

    return Card(
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            title: Text('Remind me to check in', style: context.text.titleMedium),
            subtitle: Text("Only on days you haven't logged yet", style: context.text.bodySmall),
            value: reminder.isOn,
            onChanged: (on) => _toggle(context, ref, on),
          ),
          if (reminder.isOn) ...[
            const Divider(indent: 16, endIndent: 16),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              title: Text('Time', style: context.text.titleMedium),
              trailing: Text(
                reminder.time.format(context),
                style: context.text.titleMedium?.copyWith(color: context.colors.primary),
              ),
              onTap: () => _pickTime(context, ref, reminder.time),
            ),
            if (!reminder.onTime) ...[
              const Divider(indent: 16, endIndent: 16),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: Text('Make it arrive on time', style: context.text.titleMedium),
                subtitle: Text(
                  'To save battery, your phone may hold it for up to an hour. Allow alarms to stop that.',
                  style: context.text.bodySmall,
                ),
                trailing: Icon(Icons.open_in_new, size: 20, color: context.muted),
                onTap: () => ref.read(reminderProvider.notifier).askToBeOnTime(),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await ref.read(reminderProvider.notifier).setWanted(on)) return;
    messenger.showSnackBar(
      const SnackBar(content: Text("Allow notifications for Outgrow in your phone's settings, then try again.")),
    );
  }

  Future<void> _pickTime(BuildContext context, WidgetRef ref, TimeOfDay current) async {
    final time = await showTimePicker(context: context, initialTime: current, helpText: 'Remind me at');
    if (time != null) await ref.read(reminderProvider.notifier).setTime(time);
  }
}

class _BackupCard extends ConsumerWidget {
  const _BackupCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Column(
        children: [
          ValueListenableBuilder(
            valueListenable: Hive.box('settings').listenable(keys: [lastBackupKey]),
            builder: (context, _, _) {
              final last = lastBackup();
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: Icon(Icons.save_alt, color: context.muted),
                title: Text('Save a backup', style: context.text.titleMedium),
                subtitle: Text(
                  last == null
                      ? 'Your habits are only on this phone'
                      : 'Last saved on ${DateFormat('d MMMM').format(last)}',
                  style: context.text.bodySmall,
                ),
                onTap: () => saveBackup(context, ref),
              );
            },
          ),
          const Divider(indent: 56, endIndent: 16),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Icon(Icons.settings_backup_restore, color: context.muted),
            title: Text('Restore a backup', style: context.text.titleMedium),
            subtitle: Text("Adds what's in the file and keeps what's here", style: context.text.bodySmall),
            onTap: () => restoreBackup(context, ref),
          ),
          const Divider(indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Text(
              'Backups include your slip notes and are not locked, so keep the file somewhere private.',
              style: context.text.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeRow extends StatelessWidget {
  final Badge badge;
  final bool unlocked;
  const _BadgeRow({required this.badge, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: unlocked ? context.colors.primaryContainer : context.colors.surfaceContainerHighest,
          foregroundColor: unlocked ? context.colors.onPrimaryContainer : context.muted,
          child: Icon(badge.icon, size: 20),
        ),
        title: Text(badge.name, style: context.text.titleMedium),
        subtitle: Text(badge.description, style: context.text.bodySmall),
        trailing: unlocked
            ? Icon(Icons.check_circle, color: context.colors.primary, semanticLabel: 'Earned')
            : Icon(Icons.lock_outline, color: context.muted, semanticLabel: 'Not earned yet'),
      ),
    );
  }
}
