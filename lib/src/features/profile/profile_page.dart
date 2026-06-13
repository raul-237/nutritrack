import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/services/seed_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Gradient AppBar ─────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: const Text('Mon profil'),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                    gradient: AppColors.headerGradient),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Avatar
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.5),
                              width: 2),
                        ),
                        child: Center(
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ).animate().scale(
                            begin: const Offset(0.7, 0.7),
                            duration: 500.ms,
                            curve: Curves.elasticOut,
                          ),
                      const SizedBox(height: 8),
                      Text(
                        user.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ).animate(delay: 150.ms).fade().slideY(begin: 0.2, end: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Goal badge ──────────────────────────────────────────────
                if (user.goal != null) ...[
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        kGoalLabels[user.goal] ?? user.goal!,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ).animate(delay: 100.ms).fade().slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 16),
                ],

                // ── Daily target card ───────────────────────────────────────
                if (user.dailyCalories != null)
                  _ProfileCard(
                    title: 'Besoins journaliers',
                    icon: Icons.local_fire_department_outlined,
                    delay: 120,
                    child: Column(children: [
                      _TargetRow('Calories',
                          '${user.dailyCalories!.toStringAsFixed(0)} kcal',
                          AppColors.primary),
                      const SizedBox(height: 10),
                      _TargetRow(
                          'Protéines',
                          '${user.proteinTarget?.toStringAsFixed(0) ?? '-'}g',
                          const Color(0xFF4A90D9)),
                      const SizedBox(height: 10),
                      _TargetRow(
                          'Glucides',
                          '${user.carbsTarget?.toStringAsFixed(0) ?? '-'}g',
                          AppColors.primaryLight),
                      const SizedBox(height: 10),
                      _TargetRow(
                          'Lipides',
                          '${user.fatTarget?.toStringAsFixed(0) ?? '-'}g',
                          AppColors.orange),
                    ]),
                  ),

                const SizedBox(height: 12),

                // ── Physical data card ──────────────────────────────────────
                _ProfileCard(
                  title: 'Données physiques',
                  icon: Icons.person_outline_rounded,
                  delay: 200,
                  child: Column(children: [
                    Row(children: [
                      Expanded(
                          child: _InfoTile(Icons.cake_outlined, 'Âge',
                              user.age != null ? '${user.age} ans' : '-')),
                      Expanded(
                          child: _InfoTile(
                              user.sex == 'male'
                                  ? Icons.male_rounded
                                  : Icons.female_rounded,
                              'Sexe',
                              kSexLabels[user.sex] ?? '-')),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                          child: _InfoTile(
                              Icons.monitor_weight_outlined,
                              'Poids',
                              user.weight != null
                                  ? '${user.weight} kg'
                                  : '-')),
                      Expanded(
                          child: _InfoTile(
                              Icons.height,
                              'Taille',
                              user.height != null
                                  ? '${user.height} cm'
                                  : '-')),
                    ]),
                    if (user.activityLevel != null) ...[
                      const SizedBox(height: 14),
                      _InfoTile(Icons.directions_run_rounded, 'Activité',
                          kActivityLabels[user.activityLevel] ?? '-'),
                    ],
                  ]),
                ),

                const SizedBox(height: 12),

                // ── Restrictions ────────────────────────────────────────────
                if (user.restrictions.isNotEmpty)
                  _ProfileCard(
                    title: 'Restrictions alimentaires',
                    icon: Icons.spa_outlined,
                    delay: 280,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: user.restrictions
                          .map((r) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.25)),
                                ),
                                child: Text(r,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600)),
                              ))
                          .toList(),
                    ),
                  ),

                const SizedBox(height: 20),

                // ── Section admin (visible uniquement pour leavthink@gmail.com) ──
                if (user.email == 'leavthink@gmail.com')
                  _AdminSection(),

                const SizedBox(height: 12),

                // ── Actions ─────────────────────────────────────────────────
                GestureDetector(
                  onTap: () => context.go(kRouteProfileSetup),
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4)),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_outlined, color: Colors.white),
                        SizedBox(width: 8),
                        Text('Modifier mon profil',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            )),
                      ],
                    ),
                  ),
                ).animate(delay: 340.ms).fade().slideY(begin: 0.1, end: 0),

                const SizedBox(height: 10),

                OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  icon: const Icon(Icons.logout_rounded, color: AppColors.red),
                  label: const Text('Se déconnecter',
                      style: TextStyle(color: AppColors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.red),
                    minimumSize: const Size(double.infinity, 54),
                  ),
                ).animate(delay: 380.ms).fade(),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.divider.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'NutriTrack est un outil d\'aide au suivi nutritionnel. Il ne remplace pas les conseils d\'un professionnel de santé.',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ).animate(delay: 420.ms).fade(),

                const SizedBox(height: 90),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
            'Vous devrez vous reconnecter pour accéder à votre compte.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                minimumSize: const Size(100, 44)),
            child: const Text('Déconnecter'),
          ),
        ],
      ),
    );
  }
}

// ── Reusable widgets ──────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final int delay;

  const _ProfileCard({
    required this.title,
    required this.icon,
    required this.child,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          )),
        ]),
        const SizedBox(height: 14),
        child,
      ]),
    )
        .animate(delay: Duration(milliseconds: delay))
        .fade(duration: 400.ms)
        .slideY(begin: 0.08, end: 0);
  }
}

class _TargetRow extends StatelessWidget {
  final String label, value;
  final Color color;
  const _TargetRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label,
          style: const TextStyle(
              fontSize: 14, color: AppColors.textSecondary)),
      Text(value,
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700, color: color)),
    ]);
  }
}

class _AdminSection extends StatefulWidget {
  @override
  State<_AdminSection> createState() => _AdminSectionState();
}

class _AdminSectionState extends State<_AdminSection> {
  bool _loading = false;
  String? _message;

  Future<void> _seed() async {
    setState(() { _loading = true; _message = null; });
    try {
      final count = await SeedService.seedAll();
      setState(() => _message = count == 0
          ? 'Base déjà à jour — aucun ajout.'
          : '$count aliment(s) ajouté(s) avec succès !');
    } catch (e) {
      setState(() => _message = 'Erreur : $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.admin_panel_settings_outlined,
                color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            const Text('Administration',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary)),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _seed,
              icon: _loading
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.restaurant_menu_rounded),
              label: Text(_loading
                  ? 'Chargement…'
                  : 'Peupler les aliments camerounais'),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 46)),
            ),
          ),
          if (_message != null) ...[
            const SizedBox(height: 8),
            Text(_message!,
                style: TextStyle(
                    fontSize: 12,
                    color: _message!.startsWith('Erreur')
                        ? AppColors.red
                        : AppColors.primary,
                    fontWeight: FontWeight.w500)),
          ],
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoTile(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 16, color: AppColors.primary),
      ),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
        Text(value,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600)),
      ]),
    ]);
  }
}
