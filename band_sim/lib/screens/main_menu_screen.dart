import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../engine/game_engine.dart';
import '../models/game_state.dart';
import '../models/rival_group.dart';
import '../theme/app_theme.dart';
import 'audition_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B1030), AppColors.background],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const Spacer(flex: 3),
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                  ).createShader(b),
                  child: Text('MANİFEST',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Colors.white,
                            height: 1.05,
                          )),
                ),
                const SizedBox(height: 10),
                Text('Girlbandini kur, zirveye taşı.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(color: AppColors.textSecondary)),
                const Spacer(flex: 4),
                ElevatedButton(
                  onPressed: () => _startNewCareer(context),
                  style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54)),
                  child: const Text('Yeni Kariyer Başlat'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54)),
                  child: const Text('Kariyere Devam Et'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {},
                  child: const Text('Geçmiş Kariyerler',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
                const Spacer(flex: 1),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startNewCareer(BuildContext context) {
    final engine = GameEngine(eventPool: SampleData.events());
    final state = GameState.initial(
      candidates: SampleData.candidates(),
      rivals: RivalGroup.defaults(),
    );
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AuditionScreen(state: state, engine: engine),
    ));
  }
}
