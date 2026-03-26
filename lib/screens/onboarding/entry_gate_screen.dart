import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';

class EntryGateScreen extends StatefulWidget {
  const EntryGateScreen({super.key});

  @override
  State<EntryGateScreen> createState() => _EntryGateScreenState();
}

class _EntryGateScreenState extends State<EntryGateScreen> {
  bool _isTeacher = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B18),
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
              const Spacer(),
              const _MascotPrompt(),
              const SizedBox(height: 20),
              Text(
                'EASY HO',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Start your learning journey in one step.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFFB9C2EE)),
              ),
              const SizedBox(height: 18),
              _RoleToggle(
                isTeacher: _isTeacher,
                onChanged: (value) => setState(() => _isTeacher = value),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.read<AppState>().chooseEntry(newUser: true, isTeacher: _isTeacher),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22D3EE),
                      foregroundColor: const Color(0xFF0B1220),
                      textStyle: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                    child: const Text('CREATE A NEW ACCOUNT'),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      await context.read<AppState>().signOut();
                      context.read<AppState>().chooseEntry(newUser: false, isTeacher: _isTeacher);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF334155)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Text('I ALREADY HAVE AN ACCOUNT'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MascotLogo extends StatelessWidget {
  const _MascotLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      width: 260,
      child: Image.asset('assets/mascots/yeti1.png', fit: BoxFit.contain),
    );
  }
}

class _MascotPrompt extends StatelessWidget {
  const _MascotPrompt();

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
                color: const Color(0xFF22D3EE).withOpacity(0.28),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Text(
            'Are you a student or a teacher?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const _BubbleTail(),
        const _MascotLogo(),
      ],
    );
  }
}

class _RoleToggle extends StatelessWidget {
  final bool isTeacher;
  final ValueChanged<bool> onChanged;

  const _RoleToggle({required this.isTeacher, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      children: [
        ChoiceChip(
          label: const Text('Student'),
          selected: !isTeacher,
          onSelected: (_) => onChanged(false),
          selectedColor: const Color(0xFF22D3EE),
          labelStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: !isTeacher ? const Color(0xFF0B1220) : Colors.white,
          ),
          backgroundColor: const Color(0xFF10172A),
          side: const BorderSide(color: Color(0xFF2E3A5F)),
        ),
        ChoiceChip(
          label: const Text('Teacher'),
          selected: isTeacher,
          onSelected: (_) => onChanged(true),
          selectedColor: const Color(0xFF22D3EE),
          labelStyle: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: isTeacher ? const Color(0xFF0B1220) : Colors.white,
          ),
          backgroundColor: const Color(0xFF10172A),
          side: const BorderSide(color: Color(0xFF2E3A5F)),
        ),
      ],
    );
  }
}

class _BubbleTail extends StatelessWidget {
  const _BubbleTail();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(-40, 2),
      child: CustomPaint(
        size: const Size(28, 16),
        painter: _BubbleTailPainter(),
      ),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = const Color(0xFF10172A);
    final stroke = Paint()
      ..color = const Color(0xFF2E3A5F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.72, 0)
      ..lineTo(size.width * 0.18, size.height)
      ..close();

    canvas.drawPath(path, fill);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
