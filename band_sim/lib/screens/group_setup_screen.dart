import 'package:flutter/material.dart';
import '../engine/game_engine.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import '../theme/app_theme.dart';
import 'career_screen.dart';

/// Grup adı ve konsept seçim ekranı — audition'dan sonra gelir.
class GroupSetupScreen extends StatefulWidget {
  final GameState state;
  final GameEngine engine;

  const GroupSetupScreen({super.key, required this.state, required this.engine});

  @override
  State<GroupSetupScreen> createState() => _GroupSetupScreenState();
}

class _GroupSetupScreenState extends State<GroupSetupScreen> {
  final _nameController = TextEditingController();
  GroupConcept? _selectedConcept;
  String? _nameError;

  final _conceptData = const [
    (GroupConcept.cute, 'Cute', '🎀', 'Tatlı, sevimli imaj. Geniş kitleye ulaşır.'),
    (GroupConcept.girlCrush, 'Girl Crush', '⚡', 'Güçlü, özgüvenli. Genç kadın kitlesinde güçlü.'),
    (GroupConcept.retro, 'Retro', '🎵', 'Nostaljik estetik. Niş ama sadık bir kitle.'),
    (GroupConcept.artsy, 'Artsy', '🎨', 'Yaratıcı, avangard. Eleştirmenlerden not alır.'),
    (GroupConcept.powerful, 'Powerful', '🔥', 'Ses ve performans odaklı. Kalıcı kariyer.'),
  ];

  void _confirm() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Grup adı boş olamaz');
      return;
    }
    if (_selectedConcept == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bir konsept seçmelisin'), backgroundColor: AppColors.danger),
      );
      return;
    }

    final newState = widget.engine.confirmAudition(widget.state, name, _selectedConcept!);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => CareerScreen(state: newState, engine: widget.engine)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = widget.state.selectedCandidateIds.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Grubu Kur')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Seçilen üyeler özeti
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.groups, color: AppColors.primary, size: 28),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$selectedCount üye seçildi', style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      widget.state.selectedCandidateIds
                          .map((id) => widget.state.allCandidates.firstWhere((c) => c.id == id).name)
                          .join(', '),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Text('Grubun adı', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 10),
          TextField(
            controller: _nameController,
            onChanged: (_) => setState(() => _nameError = null),
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: 'Örn: NEONA, PULSE, ECHO...',
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              errorText: _nameError,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),

          const SizedBox(height: 28),

          Text('Konsept', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('Grubunuzun sahne kimliğini belirler. Bazı olaylar konsepte göre farklı seçenekler sunar.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 14),

          ..._conceptData.map((data) {
            final (concept, label, emoji, description) = data;
            final isSelected = _selectedConcept == concept;
            return GestureDetector(
              onTap: () => setState(() => _selectedConcept = concept),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: isSelected ? AppColors.primary : AppColors.textPrimary,
                          )),
                          Text(description, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle, color: AppColors.primary),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _confirm,
              child: const Text('Kariyere Başla →'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
