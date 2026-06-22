import 'package:flutter/material.dart';
import '../engine/game_engine.dart';
import '../models/game_state.dart';
import '../models/story_event.dart';
import '../theme/app_theme.dart';

/// Hikaye olay ekranı — seçim bazlı anlatı görünümü.
/// Visual novel stilinde; metin + 2-3 seçenek.
class EventScreen extends StatefulWidget {
  final GameState state;
  final StoryEvent event;
  final GameEngine engine;
  final void Function(GameState) onChoiceMade;

  const EventScreen({
    super.key,
    required this.state,
    required this.event,
    required this.engine,
    required this.onChoiceMade,
  });

  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  int _visibleParagraph = 0;
  bool _showChoices = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    // Paragrafları sırayla göster
    _advanceParagraph();
  }

  void _advanceParagraph() {
    if (_visibleParagraph < widget.event.paragraphs.length - 1) {
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (!mounted) return;
        setState(() => _visibleParagraph++);
        _advanceParagraph();
      });
    } else {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        setState(() => _showChoices = true);
      });
    }
  }

  void _makeChoice(EventChoice choice) {
    final newState = widget.engine.applyChoice(widget.state, choice);
    widget.onChoiceMade(newState);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final choices = widget.engine.getAvailableChoices(widget.event, widget.state);

    return FadeTransition(
      opacity: _fadeAnim,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Üst: ay ve başlık
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.secondary.withOpacity(0.4)),
                      ),
                      child: Text('Ay ${widget.state.currentMonth}',
                          style: const TextStyle(fontSize: 12, color: AppColors.secondary, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(widget.event.title,
                          style: Theme.of(context).textTheme.headlineMedium),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Divider(indent: 20, endIndent: 20),

              // Anlatı metni
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  children: [
                    ...List.generate(
                      _visibleParagraph + 1,
                      (i) => _ParagraphBlock(
                        text: widget.event.paragraphs[i],
                        delay: i * 200,
                      ),
                    ),
                  ],
                ),
              ),

              // Seçenekler
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _showChoices
                    ? _ChoicePanel(choices: choices, onTap: _makeChoice)
                    : const SizedBox(height: 80, child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: 8, height: 8, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textSecondary)),
                            SizedBox(width: 10),
                            Text('...', style: TextStyle(color: AppColors.textSecondary, letterSpacing: 4)),
                          ],
                        ),
                      )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ParagraphBlock extends StatefulWidget {
  final String text;
  final int delay;
  const _ParagraphBlock({required this.text, required this.delay});

  @override
  State<_ParagraphBlock> createState() => _ParagraphBlockState();
}

class _ParagraphBlockState extends State<_ParagraphBlock> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(widget.text, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}

class _ChoicePanel extends StatelessWidget {
  final List<EventChoice> choices;
  final void Function(EventChoice) onTap;

  const _ChoicePanel({required this.choices, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text('Ne yapacaksın?',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700, letterSpacing: 1)),
          ),
          ...choices.map((choice) => _ChoiceButton(choice: choice, onTap: onTap)),
        ],
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  final EventChoice choice;
  final void Function(EventChoice) onTap;

  const _ChoiceButton({required this.choice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(choice),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(choice.label,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            if (choice.description != null) ...[
              const SizedBox(height: 3),
              Text(choice.description!,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ],
        ),
      ),
    );
  }
}
