import 'package:flutter/material.dart';
import '../engine/game_engine.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import '../theme/app_theme.dart';
import 'event_screen.dart';
import 'career_end_screen.dart';

/// Ana kariyer ekranı — aylık döngünün merkezi.
/// Aktif bir olay varsa EventScreen'i modal olarak açar.
class CareerScreen extends StatefulWidget {
  final GameState state;
  final GameEngine engine;

  const CareerScreen({super.key, required this.state, required this.engine});

  @override
  State<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends State<CareerScreen> {
  late GameState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.state;
    // Başlangıçta zaten bir olay atanmış olabilir
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAndShowEvent());
  }

  void _checkAndShowEvent() {
    if (_state.activeEvent != null && _state.phase == GamePhase.activeCareer) {
      _showEvent();
    }
  }

  void _showEvent() {
    if (_state.activeEvent == null) return;

    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => EventScreen(
          state: _state,
          event: _state.activeEvent!,
          engine: widget.engine,
          onChoiceMade: (newState) {
            Navigator.of(context).pop();
            setState(() => _state = newState);
            if (newState.phase == GamePhase.careerEnded) {
              _goToEnd();
            }
          },
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  void _advanceMonth() {
    final newState = widget.engine.advanceMonth(_state);
    setState(() => _state = newState);

    if (newState.phase == GamePhase.careerEnded) {
      _goToEnd();
      return;
    }

    if (newState.activeEvent != null) {
      Future.delayed(const Duration(milliseconds: 300), _showEvent);
    }
  }

  void _goToEnd() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
          builder: (_) =>
              CareerEndScreen(state: _state, engine: widget.engine)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = _state;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(_state.groupName),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.calendar_month,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('Ay ${_state.currentMonth}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        children: [
          // Popülerlik ve bütçe
          _ResourceRow(popularity: _state.popularity, budget: _state.budget),
          const SizedBox(height: 16),

          // Popülerlik sıralaması
          _PopularityChart(state: _state),
          const SizedBox(height: 20),

          // Üyeler
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Üyeler', style: Theme.of(context).textTheme.headlineSmall),
              Text('${_state.memberCount} kişi',
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 12),
          ..._state.members.map((m) => _MemberTile(
                name: m.name,
                personality: m.personality,
                morale: m.morale,
                overall: m.overallScore,
              )),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: AppColors.background,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _state.activeEvent != null ? _showEvent : null,
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: Text(
                    _state.activeEvent != null ? 'Olay Bekliyor!' : 'Olay Yok',
                    style: TextStyle(
                      color: _state.activeEvent != null
                          ? AppColors.warning
                          : AppColors.textSecondary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: _state.activeEvent != null
                          ? AppColors.warning
                          : AppColors.border,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _state.activeEvent == null ? _advanceMonth : null,
                  icon: const Icon(Icons.fast_forward, size: 18),
                  label: const Text('Sonraki Ay'),
                  style: ElevatedButton.styleFrom(
                    disabledBackgroundColor: AppColors.surfaceHigh,
                    disabledForegroundColor: AppColors.textSecondary,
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

class _ResourceRow extends StatelessWidget {
  final double popularity;
  final int budget;

  const _ResourceRow({required this.popularity, required this.budget});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Chip(
            icon: Icons.trending_up,
            color: AppColors.primary,
            label: 'Popülerlik',
            value: popularity.toStringAsFixed(0),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Chip(
            icon: Icons.savings_outlined,
            color: AppColors.accentCyan,
            label: 'Bütçe',
            value: '$budget₺',
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _Chip(
      {required this.icon,
      required this.color,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PopularityChart extends StatelessWidget {
  final GameState state;
  const _PopularityChart({required this.state});

  @override
  Widget build(BuildContext context) {
    final allEntries = [
      (state.groupName, state.popularity, true),
      ...state.rivals.map((r) => (r.name, r.popularity, false)),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

    final maxPop =
        allEntries.map((e) => e.$2).fold<double>(1, (p, v) => v > p ? v : p);
    final playerRank = allEntries.indexWhere((e) => e.$3) + 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sıralama', style: Theme.of(context).textTheme.titleMedium),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('#$playerRank',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(allEntries.length, (i) {
            final (name, pop, isPlayer) = allEntries[i];
            final ratio = pop / maxPop;
            final color = isPlayer ? AppColors.primary : AppColors.secondary;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                      width: 20,
                      child: Text('${i + 1}',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w700))),
                  SizedBox(
                    width: 80,
                    child: Text(name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isPlayer ? FontWeight.w800 : FontWeight.w500,
                          color: isPlayer
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ratio.clamp(0, 1),
                        minHeight: 7,
                        backgroundColor: AppColors.surfaceHigh,
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 36,
                    child: Text(pop.toStringAsFixed(0),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final String name;
  final PersonalityType personality;
  final int morale;
  final double overall;

  const _MemberTile(
      {required this.name,
      required this.personality,
      required this.morale,
      required this.overall});

  @override
  Widget build(BuildContext context) {
    final moraleColor = morale > 60
        ? AppColors.success
        : morale > 30
            ? AppColors.warning
            : AppColors.danger;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.secondary.withOpacity(0.15),
            child:
                const Icon(Icons.person, color: AppColors.secondary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleMedium),
                Text(_personalityLabel(personality),
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${overall.toStringAsFixed(0)} OVR',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.favorite, size: 12, color: AppColors.danger),
                  const SizedBox(width: 3),
                  Text('$morale',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: moraleColor)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _personalityLabel(PersonalityType t) {
    const map = {
      PersonalityType.leader: 'Lider',
      PersonalityType.mediator: 'Arabulucu',
      PersonalityType.perfectionist: 'Mükemmeliyetçi',
      PersonalityType.jokester: 'Şakacı',
      PersonalityType.loneWolf: 'Yalnız Kurt',
      PersonalityType.dramaQueen: 'Drama Kraliçesi',
      PersonalityType.freeSpirit: 'Özgür Ruh',
      PersonalityType.supportive: 'Destekçi',
    };
    return map[t] ?? t.name;
  }
}
