import 'package:flutter/material.dart';
import '../engine/game_engine.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import '../models/rival_group.dart';
import '../theme/app_theme.dart';
import 'audition_screen.dart';

/// Kariyer bitiş ekranı — başarı, başarısızlık veya dağılma.
class CareerEndScreen extends StatelessWidget {
  final GameState state;
  final GameEngine engine;

  const CareerEndScreen({super.key, required this.state, required this.engine});

  @override
  Widget build(BuildContext context) {
    final isSuccess = state.endReason == CareerEndReason.retired;
    final isScandal = state.endReason == CareerEndReason.scandal;

    final (emoji, title, color) = switch (state.endReason) {
      CareerEndReason.retired => (
          '🏆',
          'Kariyer Tamamlandı',
          AppColors.rarityLegendary
        ),
      CareerEndReason.scandal => ('📰', 'Skandal!', AppColors.danger),
      CareerEndReason.disbanded => ('💔', 'Grup Dağıldı', AppColors.secondary),
      CareerEndReason.flopped || null => (
          '📉',
          'Kariyer Erken Bitti',
          AppColors.warning
        ),
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(flex: 2),

              // İkon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.12),
                  border: Border.all(color: color, width: 2),
                ),
                child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 44))),
              ),

              const SizedBox(height: 24),
              Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .displayMedium
                      ?.copyWith(color: color),
                  textAlign: TextAlign.center),

              const SizedBox(height: 8),
              Text(state.groupName,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center),

              const SizedBox(height: 24),

              // İstatistikler
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _StatRow('Kariyer Süresi', '${state.currentMonth} ay'),
                    const SizedBox(height: 10),
                    _StatRow('Popülerlik', state.popularity.toStringAsFixed(0)),
                    const SizedBox(height: 10),
                    _StatRow('Üye Sayısı', '${state.memberCount} kişi kaldı'),
                    const SizedBox(height: 10),
                    _StatRow('Kariyer #', '${state.careerNumber}. kariyer'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              if (state.endNarrative != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Text(state.endNarrative!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                            height: 1.6,
                          ),
                      textAlign: TextAlign.center),
                ),

              const Spacer(flex: 3),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _startNewCareer(context),
                  child: const Text('Yeni Kariyer Başlat'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Ana Menüye Dön',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startNewCareer(BuildContext context) {
    final newState = GameState.initial(
      candidates: state.allCandidates,
      rivals: RivalGroup.defaults(),
      careerNumber: state.careerNumber + 1,
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => AuditionScreen(state: newState, engine: engine),
      ),
      (route) => false,
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                fontSize: 14)),
      ],
    );
  }
}
