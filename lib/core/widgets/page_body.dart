import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Scrolling page content, centred and width-limited on large screens.
class PageBody extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets padding;

  const PageBody({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(AppTheme.gutter, 16, AppTheme.gutter, 32),
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: Padding(
            padding: padding,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ),
    );
  }
}

/// A page's main button, pinned below its scrolling content.
class BottomAction extends StatelessWidget {
  final Widget child;
  const BottomAction({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 16),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

/// Two answers of equal weight: side by side, or stacked when large text would
/// squeeze them.
class ChoicePair extends StatelessWidget {
  final Widget first;
  final Widget second;
  const ChoicePair({super.key, required this.first, required this.second});

  @override
  Widget build(BuildContext context) {
    if (context.hasLargeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [first, const SizedBox(height: 12), second],
      );
    }
    return Row(children: [Expanded(child: first), const SizedBox(width: 12), Expanded(child: second)]);
  }
}

class LoadError extends StatelessWidget {
  final VoidCallback onRetry;
  const LoadError({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Your habits couldn't be loaded.", style: context.text.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
