import 'dart:math';

import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../providers/app_state.dart';

class MascotIntroScreen extends StatefulWidget {
  const MascotIntroScreen({super.key});

  @override
  State<MascotIntroScreen> createState() => _MascotIntroScreenState();
}

class _MascotIntroScreenState extends State<MascotIntroScreen> with SingleTickerProviderStateMixin {
  late final PageController _controller;
  late final AnimationController _floatController;

  int _pageIndex = 0;

  final Set<String> _selectedSubjects = {'Mathematics'};
  final Set<String> _selectedWeakSubjects = {'Mathematics'};
  String _selectedLevel = 'Class 8';
  String _selectedExpectation = 'Boost my exam confidence';
  String _selectedGoal = '15 minutes a day';

  late final List<_MascotPage> _pages = [
    const _MascotPage(
      title: "Hello, I'm Yeti.",
      subtitle: 'Your personal study companion for SEE and +2 success.',
      row: 0,
      col: 0,
      buttonLabel: 'Continue',
      kind: _PageKind.intro,
      assetPath: 'assets/mascots/yeti3.png',
    ),
    const _MascotPage(
      title: 'Five quick questions',
      subtitle: 'Answer these to personalize your learning plan.',
      row: 0,
      col: 1,
      buttonLabel: 'Continue',
      kind: _PageKind.info,
      assetPath: 'assets/mascots/yeti4.png',
    ),
    const _MascotPage(
      title: 'What are you studying?',
      subtitle: 'Select your current class so I can set the right level.',
      row: 2,
      col: 4,
      buttonLabel: 'Next',
      kind: _PageKind.level,
      assetPath: 'assets/mascots/yeti5.png',
    ),
    const _MascotPage(
      title: 'Choose up to three subjects',
      subtitle: 'Select focus areas to shape your learning path.',
      row: 3,
      col: 1,
      buttonLabel: 'Next',
      kind: _PageKind.subjects,
      assetPath: 'assets/mascots/1.png',
    ),
    const _MascotPage(
      title: 'Where do you need the most support?',
      subtitle: 'Pick up to three so I can target your weak spots.',
      row: 1,
      col: 2,
      buttonLabel: 'Next',
      kind: _PageKind.weakness,
      assetPath: 'assets/mascots/e.png',
    ),
    const _MascotPage(
      title: 'How much time can you commit daily?',
      subtitle: 'Set a goal and I will pace your plan.',
      row: 3,
      col: 0,
      buttonLabel: 'Next',
      kind: _PageKind.goal,
      assetPath: 'assets/mascots/s.png',
    ),
    const _MascotPage(
      title: 'What would you like to achieve first?',
      subtitle: 'Pick a primary outcome to guide your plan.',
      row: 4,
      col: 4,
      buttonLabel: 'Start',
      kind: _PageKind.expectation,
      assetPath: 'assets/mascots/yeti5.png',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _next() {
    if (_pageIndex < _pages.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    } else {
      context.read<AppState>().markIntroSeen();
    }
  }

  void _back() {
    if (_pageIndex == 0) return;
    _controller.previousPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_pageIndex];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF070B18), Color(0xFF0B1220), Color(0xFF1A1230)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _back,
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                    const Spacer(),
                    _ProgressDots(count: _pages.length, index: _pageIndex),
                    const Spacer(),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _pageIndex = index),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final item = _pages[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _floatController,
                            builder: (context, child) {
                              final offset = sin(_floatController.value * pi * 2) * 6;
                              return Transform.translate(offset: Offset(0, offset), child: child);
                            },
                            child: _MascotBubble(
                              sprite: _buildSprite(item),
                              text: item.title,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            item.subtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: const Color(0xFFB9C2EE)),
                          ),
                          if (item.kind != _PageKind.intro && item.kind != _PageKind.info)
                            const SizedBox(height: 24),
                          _buildSelectionPanel(item.kind),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22D3EE),
                      foregroundColor: const Color(0xFF0B1220),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                    child: Text(page.buttonLabel.toUpperCase()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionPanel(_PageKind kind) {
    switch (kind) {
      case _PageKind.level:
        return _choiceChips(
          options: const ['Class 8', 'Class 12'],
          selected: {_selectedLevel},
          max: 1,
          onChange: (value) {
            setState(() => _selectedLevel = value);
            context.read<AppState>().setOnboardingClassFromLabel(value);
          },
        );
      case _PageKind.subjects:
        return _choiceChips(
          options: const ['Mathematics', 'Science', 'English', 'Social Studies', 'Computer'],
          selected: _selectedSubjects,
          max: 3,
          onChange: (value) => _toggleSelection(_selectedSubjects, value, 3),
        );
      case _PageKind.weakness:
        return _choiceChips(
          options: const ['Mathematics', 'Science', 'English', 'Social Studies', 'Computer'],
          selected: _selectedWeakSubjects,
          max: 3,
          onChange: (value) => _toggleSelection(_selectedWeakSubjects, value, 3),
        );
      case _PageKind.expectation:
        return _choiceChips(
          options: const ['Boost my exam confidence', 'Improve weak topics', 'Master past questions', 'Build daily streaks'],
          selected: {_selectedExpectation},
          max: 1,
          onChange: (value) => setState(() => _selectedExpectation = value),
        );
      case _PageKind.goal:
        return _choiceChips(
          options: const ['10 minutes a day', '15 minutes a day', '30 minutes a day', '1 hour a day'],
          selected: {_selectedGoal},
          max: 1,
          onChange: (value) => setState(() => _selectedGoal = value),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _choiceChips({
    required List<String> options,
    required Set<String> selected,
    required int max,
    required ValueChanged<String> onChange,
  }) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: options.map((option) {
        final isSelected = selected.contains(option);
        return ChoiceChip(
          label: Text(option),
          selected: isSelected,
          selectedColor: const Color(0xFF22D3EE).withOpacity(0.22),
          backgroundColor: const Color(0xFF111827),
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFFB9C2EE),
            fontWeight: FontWeight.w700,
          ),
          onSelected: (_) => onChange(option),
        );
      }).toList(),
    );
  }

  void _toggleSelection(Set<String> selected, String value, int max) {
    setState(() {
      if (selected.contains(value)) {
        selected.remove(value);
        if (selected.isEmpty) {
          selected.add(value);
        }
      } else {
        if (selected.length >= max) return;
        selected.add(value);
      }
    });
  }

  Widget _buildSprite(_MascotPage page) {
    if (page.assetPath != null) {
      return SizedBox(
        width: 320,
        height: 320,
        child: Image.asset(page.assetPath!, fit: BoxFit.contain),
      );
    }
    return _MascotSprite(row: page.row, col: page.col, size: 320);
  }
}

class _MascotBubble extends StatelessWidget {
  final Widget sprite;
  final String text;

  const _MascotBubble({required this.sprite, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF10172A),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF2E3A5F)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8B5CF6).withOpacity(0.35),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 0),
        sprite,
      ],
    );
  }
}

class _MascotSprite extends StatelessWidget {
  final int row;
  final int col;
  final double size;

  const _MascotSprite({required this.row, required this.col, this.size = 320});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipRect(
        child: Align(
          alignment: Alignment(-1 + col * 0.5, -1 + row * 0.5),
          widthFactor: 1 / 5,
          heightFactor: 1 / 5,
          child: Image.asset('assets/mascots/yeti_sheet.jpg', fit: BoxFit.cover),
        ),
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  final int count;
  final int index;

  const _ProgressDots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        count,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: 6,
          width: i == index ? 22 : 8,
          decoration: BoxDecoration(
            color: i == index ? const Color(0xFF7CFF5B) : const Color(0xFF2E3A5F),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _MascotPage {
  final String title;
  final String subtitle;
  final int row;
  final int col;
  final String buttonLabel;
  final _PageKind kind;
  final String? assetPath;

  const _MascotPage({
    required this.title,
    required this.subtitle,
    required this.row,
    required this.col,
    required this.buttonLabel,
    required this.kind,
    this.assetPath,
  });
}

enum _PageKind {
  intro,
  info,
  level,
  subjects,
  weakness,
  goal,
  expectation,
}

