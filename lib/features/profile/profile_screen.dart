import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/page_body.dart';
import '../gamification/badges_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(badgesProvider);

    return PageBody(
      children: [
        Semantics(header: true, child: Text('Settings', style: context.text.headlineLarge)),
        const SizedBox(height: 24),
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
          'Outgrow 1.0.0 · Made with ❤️ by Dhruwayush',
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
