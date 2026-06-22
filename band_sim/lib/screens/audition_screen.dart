import 'package:flutter/material.dart';

import '../engine/game_engine.dart';
import '../models/game_state.dart';
import '../theme/app_theme.dart';
import '../widgets/candidate_card.dart';
import 'group_setup_screen.dart';

/// Audition ekranı: 20'ye kadar aday arasından 3-6 kişi seçilir.
/// Seçim sırası kimya ipuçları aracılığıyla hikayeyi etkiler.
class AuditionScreen extends StatefulWidget {
  final GameState state;
  final GameEngine engine;

  const AuditionScreen({super.key, required this.state, required this.engine});

  @override
  State<AuditionScreen> createState() => _AuditionScreenState();
}

class _AuditionScreenState extends State<AuditionScreen> {
  late GameState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.state;
  }

  void _toggle(String id) {
    setState(() {
      _state = widget.engine.toggleCandidate(_state, id);
    });
  }

  void _proceed() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => GroupSetupScreen(state: _state, engine: widget.engine),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final selected = _state.selectedCandidateIds;
    final isMax = selected.length >= 6;
    final canProceed = selected.length >= 3;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audition'),
        actions: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: canProceed
                    ? AppColors.primary.withOpacity(0.15)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: canProceed ? AppColors.primary : AppColors.border),
              ),
              child: Text(
                '${selected.length} / 6 seçildi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color:
                      canProceed ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Başlık bandı
          Container(
            width: double.infinity,
            color: AppColors.surface,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Grubunu seç',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'En az 3, en fazla 6 aday seçebilirsin. Kimya ipuçlarına dikkat et — seçimlerin hikayeyi şekillendirir.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          // Aday listesi
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              itemCount: _state.allCandidates.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final candidate = _state.allCandidates[index];
                final isSelected = selected.contains(candidate.id);
                return CandidateCard(
                  candidate: candidate,
                  isSelected: isSelected,
                  isDisabled: isMax && !isSelected,
                  onTap: () => _toggle(candidate.id),
                );
              },
            ),
          ),
        ],
      ),

      // Alt buton
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          color: AppColors.background,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!canProceed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'En az 3 aday seçmelisin',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: canProceed ? _proceed : null,
                  style: ElevatedButton.styleFrom(
                    disabledBackgroundColor: AppColors.surfaceHigh,
                    disabledForegroundColor: AppColors.textSecondary,
                  ),
                  child: const Text('Grubu Kur →'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
