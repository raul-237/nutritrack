import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/providers/auth_provider.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage>
    with SingleTickerProviderStateMixin {
  final _formKey     = GlobalKey<FormState>();
  final _ageCtrl     = TextEditingController();
  final _weightCtrl  = TextEditingController();
  final _heightCtrl  = TextEditingController();

  String _sex      = 'male';
  String _activity = 'moderate';
  String _goal     = 'maintenance';
  final Set<String> _restrictions = {};
  int _step = 0;

  static const _restrictionOptions = [
    'Diabète', 'Hypertension', 'Végétarien', 'Végétalien',
    'Sans gluten', 'Sans lactose',
  ];

  static const _activityData = [
    _ActivityOption('sedentary',   'Sédentaire',           '< 1h debout/jour',           Icons.chair_outlined),
    _ActivityOption('light',       'Légèrement actif',     '1–3 séances / semaine',       Icons.directions_walk),
    _ActivityOption('moderate',    'Modérément actif',     '3–5 séances / semaine',       Icons.directions_bike_outlined),
    _ActivityOption('active',      'Actif',                '5–6 séances / semaine',       Icons.fitness_center_outlined),
    _ActivityOption('very_active', 'Très actif',           'Entraînement quotidien',      Icons.directions_run),
  ];

  static const _goalData = [
    _GoalOption('weight_loss',   'Perte de poids',              Icons.trending_down_rounded,  Color(0xFF4A90D9)),
    _GoalOption('maintenance',   'Maintien du poids',           Icons.balance_rounded,         AppColors.primary),
    _GoalOption('muscle_gain',   'Prise de masse',              Icons.trending_up_rounded,     Color(0xFFF09058)),
    _GoalOption('rebalancing',   'Rééquilibrage alimentaire',   Icons.spa_outlined,            Color(0xFF9B59B6)),
  ];

  @override
  void dispose() {
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.updateProfile({
      'age': int.parse(_ageCtrl.text),
      'sex': _sex,
      'weight': double.parse(_weightCtrl.text),
      'height': double.parse(_heightCtrl.text),
      'activity_level': _activity,
      'goal': _goal,
      'restrictions': _restrictions.toList(),
    });
    if (!mounted) return;
    if (ok) context.go(kRouteDashboard);
  }

  void _nextStep() {
    if (_step == 0 && !_formKey.currentState!.validate()) return;
    setState(() => _step++);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: Column(
        children: [
          // ── Gradient header ───────────────────────────────────────────────
          _SetupHeader(step: _step),

          // ── Step content ──────────────────────────────────────────────────
          Expanded(
            child: Form(
              key: _formKey,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, anim) => SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.08, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: _buildStepContent(),
              ),
            ),
          ),

          // ── Navigation ────────────────────────────────────────────────────
          _NavButtons(
            step: _step,
            onBack: () => setState(() => _step--),
            onNext: _nextStep,
            onSubmit: _submit,
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return _StepPhysical(
          key: const ValueKey(0),
          sex: _sex,
          ageCtrl: _ageCtrl,
          weightCtrl: _weightCtrl,
          heightCtrl: _heightCtrl,
          onSexChanged: (v) => setState(() => _sex = v),
        );
      case 1:
        return _StepActivity(
          key: const ValueKey(1),
          activity: _activity,
          goal: _goal,
          activityData: _activityData,
          goalData: _goalData,
          onActivityChanged: (v) => setState(() => _activity = v),
          onGoalChanged: (v) => setState(() => _goal = v),
        );
      default:
        return _StepRestrictions(
          key: const ValueKey(2),
          restrictions: _restrictions,
          options: _restrictionOptions,
          onToggle: (r, v) => setState(() => v
              ? _restrictions.add(r)
              : _restrictions.remove(r)),
        );
    }
  }
}

// ── Header ────────────────────────────────────────────────────────────────────
class _SetupHeader extends StatelessWidget {
  final int step;
  const _SetupHeader({required this.step});

  static const _stepTitles  = ['Données physiques', 'Activité & Objectif', 'Restrictions'];
  static const _stepIcons   = [Icons.person_outline, Icons.fitness_center_outlined, Icons.spa_outlined];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.of(context).headerGradient),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step dots
              Row(
                children: List.generate(3, (i) {
                  final done    = i < step;
                  final current = i == step;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 4,
                        decoration: BoxDecoration(
                          color: done || current
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 16),

              Row(children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_stepIcons[step], color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    'Étape ${step + 1} sur 3',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    _stepTitles[step],
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ]),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Step 0 — Physical data ────────────────────────────────────────────────────
class _StepPhysical extends StatelessWidget {
  final String sex;
  final TextEditingController ageCtrl;
  final TextEditingController weightCtrl;
  final TextEditingController heightCtrl;
  final ValueChanged<String> onSexChanged;

  const _StepPhysical({
    super.key,
    required this.sex,
    required this.ageCtrl,
    required this.weightCtrl,
    required this.heightCtrl,
    required this.onSexChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ces données permettent de calculer vos besoins caloriques personnalisés.',
            style: Theme.of(context).textTheme.bodyMedium,
          )
              .animate()
              .fade(duration: 400.ms),

          const SizedBox(height: 20),

          // Sex selector
          Text('Sexe biologique', style: Theme.of(context).textTheme.titleMedium)
              .animate(delay: 60.ms).fade(),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _SexCard(
                  label: 'Homme',
                  icon: Icons.male_rounded,
                  selected: sex == 'male',
                  onTap: () => onSexChanged('male'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SexCard(
                  label: 'Femme',
                  icon: Icons.female_rounded,
                  selected: sex == 'female',
                  onTap: () => onSexChanged('female'),
                ),
              ),
            ],
          ).animate(delay: 100.ms).fade(duration: 400.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: 20),

          _numField(ageCtrl, 'Âge (années)', Icons.cake_outlined,
              delay: 160,
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return (n == null || n < 10 || n > 100)
                    ? 'Âge entre 10 et 100 ans'
                    : null;
              }),

          const SizedBox(height: 14),

          Row(children: [
            Expanded(
              child: _numField(weightCtrl, 'Poids (kg)',
                  Icons.monitor_weight_outlined,
                  delay: 200,
                  decimal: true,
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    return (n == null || n < 20 || n > 300)
                        ? '20–300 kg'
                        : null;
                  }),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _numField(heightCtrl, 'Taille (cm)', Icons.height,
                  delay: 240,
                  decimal: true,
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    return (n == null || n < 100 || n > 250)
                        ? '100–250 cm'
                        : null;
                  }),
            ),
          ]).animate(delay: 220.ms).fade(duration: 400.ms),
        ],
      ),
    );
  }

  Widget _numField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    required int delay,
    bool decimal = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: decimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.number,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: validator,
    )
        .animate(delay: Duration(milliseconds: delay))
        .fade(duration: 400.ms)
        .slideX(begin: -0.08, end: 0);
  }
}

class _SexCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _SexCard({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.of(context).surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.of(context).divider,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4))]
              : null,
        ),
        child: Column(children: [
          Icon(icon, color: selected ? Colors.white : AppColors.of(context).textSecondary, size: 32),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: selected ? Colors.white : AppColors.of(context).textPrimary, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

// ── Step 1 — Activity & Goal ──────────────────────────────────────────────────
class _ActivityOption {
  final String key, label, subtitle;
  final IconData icon;
  const _ActivityOption(this.key, this.label, this.subtitle, this.icon);
}

class _GoalOption {
  final String key, label;
  final IconData icon;
  final Color color;
  const _GoalOption(this.key, this.label, this.icon, this.color);
}

class _StepActivity extends StatelessWidget {
  final String activity;
  final String goal;
  final List<_ActivityOption> activityData;
  final List<_GoalOption> goalData;
  final ValueChanged<String> onActivityChanged;
  final ValueChanged<String> onGoalChanged;

  const _StepActivity({
    super.key,
    required this.activity,
    required this.goal,
    required this.activityData,
    required this.goalData,
    required this.onActivityChanged,
    required this.onGoalChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text("Niveau d'activité physique",
              style: Theme.of(context).textTheme.titleMedium)
              .animate().fade(),

          const SizedBox(height: 12),

          ...List.generate(activityData.length, (i) {
            final opt = activityData[i];
            final sel = activity == opt.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ActivityCard(
                option: opt,
                selected: sel,
                onTap: () => onActivityChanged(opt.key),
              )
                  .animate(delay: Duration(milliseconds: 60 + i * 40))
                  .fade(duration: 350.ms)
                  .slideX(begin: 0.08, end: 0),
            );
          }),

          const SizedBox(height: 20),

          Text('Objectif nutritionnel',
              style: Theme.of(context).textTheme.titleMedium)
              .animate(delay: 260.ms).fade(),

          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.35,
            children: List.generate(goalData.length, (i) {
              final opt = goalData[i];
              final sel = goal == opt.key;
              return _GoalCard(option: opt, selected: sel, onTap: () => onGoalChanged(opt.key))
                  .animate(delay: Duration(milliseconds: 280 + i * 50))
                  .fade(duration: 350.ms)
                  .scale(begin: const Offset(0.9, 0.9));
            }),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final _ActivityOption option;
  final bool selected;
  final VoidCallback onTap;
  const _ActivityCard({required this.option, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.of(context).surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.of(context).divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : AppColors.of(context).background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(option.icon,
                color: selected ? Colors.white : AppColors.of(context).textSecondary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(option.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.primary : AppColors.of(context).textPrimary,
                    fontSize: 14,
                  )),
              Text(option.subtitle,
                  style: TextStyle(fontSize: 11, color: AppColors.of(context).textSecondary)),
            ]),
          ),
          if (selected) Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
        ]),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final _GoalOption option;
  final bool selected;
  final VoidCallback onTap;
  const _GoalCard({required this.option, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? option.color.withValues(alpha: 0.1) : AppColors.of(context).surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? option.color : AppColors.of(context).divider,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: option.color.withValues(alpha: 0.18), blurRadius: 10, offset: const Offset(0, 4))]
              : null,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(option.icon, color: selected ? option.color : AppColors.of(context).textSecondary, size: 30),
          const SizedBox(height: 8),
          Text(
            option.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? option.color : AppColors.of(context).textPrimary,
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Step 2 — Restrictions ─────────────────────────────────────────────────────
class _StepRestrictions extends StatelessWidget {
  final Set<String> restrictions;
  final List<String> options;
  final void Function(String, bool) onToggle;

  const _StepRestrictions({
    super.key,
    required this.restrictions,
    required this.options,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sélectionnez vos restrictions alimentaires (optionnel).',
            style: Theme.of(context).textTheme.bodyMedium,
          ).animate().fade(),

          const SizedBox(height: 20),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(options.length, (i) {
              final r = options[i];
              final sel = restrictions.contains(r);
              return _RestrictionChip(
                label: r,
                selected: sel,
                onTap: () => onToggle(r, !sel),
              )
                  .animate(delay: Duration(milliseconds: 60 + i * 40))
                  .fade(duration: 350.ms)
                  .scale(begin: const Offset(0.85, 0.85));
            }),
          ),

          const SizedBox(height: 28),

          // Health disclaimer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline_rounded,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'NutriTrack est un outil d\'aide au suivi nutritionnel. Il ne remplace pas les conseils d\'un professionnel de santé. Tout régime doit être suivi par un médecin ou nutritionniste.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.of(context).textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ]),
          ).animate(delay: 300.ms).fade(duration: 400.ms),
        ],
      ),
    );
  }
}

class _RestrictionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _RestrictionChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.of(context).surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.of(context).divider,
              width: selected ? 2 : 1),
          boxShadow: selected
              ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 8)]
              : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (selected) ...[
            Icon(Icons.check_rounded, color: Colors.white, size: 14),
            const SizedBox(width: 4),
          ],
          Text(label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.of(context).textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              )),
        ]),
      ),
    );
  }
}

// ── Navigation buttons ────────────────────────────────────────────────────────
class _NavButtons extends StatelessWidget {
  final int step;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  const _NavButtons({
    required this.step,
    required this.onBack,
    required this.onNext,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: AppColors.of(context).surface,
          border: Border(top: BorderSide(color: AppColors.of(context).divider)),
        ),
        child: Row(
          children: [
            if (step > 0) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onBack,
                  icon: Icon(Icons.arrow_back_ios_new_rounded, size: 16),
                  label: const Text('Précédent'),
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: auth.loading ? null : (step < 2 ? onNext : onSubmit),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Center(
                    child: auth.loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                step < 2 ? 'Suivant' : 'Terminer',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                step < 2
                                    ? Icons.arrow_forward_ios_rounded
                                    : Icons.check_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
