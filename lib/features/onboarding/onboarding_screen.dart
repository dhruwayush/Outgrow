import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/growth_ring.dart';
import '../../core/widgets/page_body.dart';
import '../habits/model/habit_days.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static final _pages = [
    (
      marks: List.filled(12, DayMark.clean),
      title: "Track the days you didn't.",
      body: 'Every day you go without the habit grows a leaf. Thirty days fill the ring.',
    ),
    (
      marks: [for (var i = 0; i < 21; i++) i == 12 ? DayMark.slip : DayMark.clean],
      title: "A slip doesn't start you over.",
      body: 'It adds one amber leaf. The rest of your ring stays, and the next leaf grows after it.',
    ),
    (
      marks: List.filled(30, DayMark.clean),
      title: 'Urges pass. Wait this one out.',
      body: 'When one hits, start the three-minute timer from the top of Today.',
    ),
  ];

  final _pageController = PageController();
  int _page = 0;

  bool get _isLast => _page == _pages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(_page + 1);
    } else {
      _pageController.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeInOutCubic);
    }
  }

  /// Straight on to the first habit; closing that screen lands on Today.
  Future<void> _finish() async {
    await Hive.box('settings').put('onboarding_seen', true);
    if (mounted) context.go('/create-habit');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Visibility(
                visible: !_isLast,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextButton(onPressed: _finish, child: const Text('Skip')),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _page = page),
                children: [
                  for (final page in _pages) _OnboardingPage(marks: page.marks, title: page.title, body: page.body),
                ],
              ),
            ),
            Semantics(
              label: 'Page ${_page + 1} of ${_pages.length}',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? context.colors.primary : context.colors.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            BottomAction(
              child: FilledButton(onPressed: _next, child: Text(_isLast ? 'Add your first habit' : 'Next')),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final List<DayMark> marks;
  final String title;
  final String body;

  const _OnboardingPage({required this.marks, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              GrowthRing(marks: marks, size: 248, growIn: true, semanticLabel: ''),
              const SizedBox(height: 36),
              Text(title, textAlign: TextAlign.center, style: context.text.headlineLarge),
              const SizedBox(height: 12),
              Text(
                body,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge?.copyWith(color: context.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
