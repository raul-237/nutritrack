import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/l10n/tr.dart';
import '../../core/theme.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/services/seed_service.dart';

// Language display data used only in the picker
class _LangItem {
  final String code, native, flag;
  const _LangItem(this.code, this.native, this.flag);
}

const _kLangs = [
  _LangItem('fr', 'Français',  '🇫🇷'),
  _LangItem('en', 'English',   '🇬🇧'),
  _LangItem('es', 'Español',   '🇪🇸'),
  _LangItem('de', 'Deutsch',   '🇩🇪'),
  _LangItem('zh', '中文',       '🇨🇳'),
  _LangItem('ar', 'العربية',   '🇸🇦'),
  _LangItem('it', 'Italiano',  '🇮🇹'),
  _LangItem('pt', 'Português', '🇵🇹'),
];

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t    = Tr.of(context);
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: CustomScrollView(
        slivers: [
          // ── Gradient AppBar ─────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: Text(t.pageProfile),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                    gradient: AppColors.of(context).headerGradient),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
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
                            style: TextStyle(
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
                        style: TextStyle(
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
                        t.goalLabels[user.goal] ?? user.goal!,
                        style: TextStyle(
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
                    title: t.dailyNeeds,
                    icon: Icons.local_fire_department_outlined,
                    delay: 120,
                    child: Column(children: [
                      _TargetRow(t.calories,
                          '${user.dailyCalories!.toStringAsFixed(0)} kcal',
                          AppColors.primary),
                      const SizedBox(height: 10),
                      _TargetRow(
                          t.proteins,
                          '${user.proteinTarget?.toStringAsFixed(0) ?? '-'}g',
                          const Color(0xFF4A90D9)),
                      const SizedBox(height: 10),
                      _TargetRow(
                          t.carbs,
                          '${user.carbsTarget?.toStringAsFixed(0) ?? '-'}g',
                          AppColors.primaryLight),
                      const SizedBox(height: 10),
                      _TargetRow(
                          t.fats,
                          '${user.fatTarget?.toStringAsFixed(0) ?? '-'}g',
                          AppColors.orange),
                    ]),
                  ),

                const SizedBox(height: 12),

                // ── Physical data card ──────────────────────────────────────
                _ProfileCard(
                  title: t.physicalData,
                  icon: Icons.person_outline_rounded,
                  delay: 200,
                  child: Column(children: [
                    Row(children: [
                      Expanded(
                          child: _InfoTile(
                              Icons.cake_outlined,
                              t.ageLabel,
                              user.age != null
                                  ? '${user.age} ${t.years}'
                                  : '-')),
                      Expanded(
                          child: _InfoTile(
                              user.sex == 'male'
                                  ? Icons.male_rounded
                                  : Icons.female_rounded,
                              t.sexLabel,
                              t.sexLabels[user.sex] ?? '-')),
                    ]),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                          child: _InfoTile(
                              Icons.monitor_weight_outlined,
                              t.weightLabel,
                              user.weight != null
                                  ? '${user.weight} kg'
                                  : '-')),
                      Expanded(
                          child: _InfoTile(
                              Icons.height,
                              t.heightLabel,
                              user.height != null
                                  ? '${user.height} cm'
                                  : '-')),
                    ]),
                    if (user.activityLevel != null) ...[
                      const SizedBox(height: 14),
                      _InfoTile(
                          Icons.directions_run_rounded,
                          t.activityLabel,
                          t.activityLabels[user.activityLevel] ?? '-'),
                    ],
                  ]),
                ),

                const SizedBox(height: 12),

                // ── Language picker card ────────────────────────────────────
                _LanguageCard(t: t),

                const SizedBox(height: 12),

                // ── Theme toggle ────────────────────────────────────────────
                _ThemeToggleCard(),

                const SizedBox(height: 12),

                // ── Restrictions ────────────────────────────────────────────
                if (user.restrictions.isNotEmpty)
                  _ProfileCard(
                    title: t.dietRestrictions,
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
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600)),
                              ))
                          .toList(),
                    ),
                  ),

                const SizedBox(height: 20),

                // ── Admin section (leavthink@gmail.com only) ─────────────────
                if (user.email == 'leavthink@gmail.com')
                  _AdminSection(),

                const SizedBox(height: 12),

                // ── Edit profile button ─────────────────────────────────────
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_outlined, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(t.editProfile,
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
                  onPressed: () => _confirmLogout(context, t),
                  icon: Icon(Icons.logout_rounded, color: AppColors.red),
                  label: Text(t.logout,
                      style: TextStyle(color: AppColors.red)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.red),
                    minimumSize: const Size(double.infinity, 54),
                  ),
                ).animate(delay: 380.ms).fade(),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).divider.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'NutriTrack est un outil d\'aide au suivi nutritionnel. Il ne remplace pas les conseils d\'un professionnel de santé.',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.of(context).textSecondary),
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

  void _confirmLogout(BuildContext context, Tr t) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.logoutConfirm),
        content: Text(t.logoutBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t.cancel)),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.red,
                minimumSize: const Size(100, 44)),
            child: Text(t.logout),
          ),
        ],
      ),
    );
  }
}

// ── Language card ─────────────────────────────────────────────────────────────

class _LanguageCard extends StatelessWidget {
  final Tr t;
  const _LanguageCard({required this.t});

  @override
  Widget build(BuildContext context) {
    final lang     = context.watch<LanguageProvider>();
    final current  = _kLangs.firstWhere(
      (l) => l.code == lang.code,
      orElse: () => const _LangItem('fr', 'Français', '🇫🇷'),
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.of(context).divider),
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
          Icon(Icons.language_rounded,
              color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Text(t.language,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.of(context).textPrimary)),
        ]),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => _showPicker(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(children: [
              Text(current.flag,
                  style: TextStyle(fontSize: 22),
                  textScaler: TextScaler.noScaling),
              const SizedBox(width: 12),
              Text(current.native,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.of(context).textPrimary)),
              const Spacer(),
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.of(context).textSecondary, size: 20),
            ]),
          ),
        ),
      ]),
    ).animate(delay: 240.ms).fade(duration: 400.ms).slideY(begin: 0.08, end: 0);
  }

  void _showPicker(BuildContext context) {
    final langProv = context.read<LanguageProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).surface,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        final bottomPad = MediaQuery.of(ctx).padding.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPad + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.of(context).divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(t.changeLanguage,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.of(context).textPrimary)),
              const SizedBox(height: 8),
              // Liste scrollable
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _kLangs.length,
                  itemBuilder: (_, i) {
                    final l        = _kLangs[i];
                    final selected = l.code == langProv.code;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text(l.flag,
                          style: TextStyle(fontSize: 24),
                          textScaler: TextScaler.noScaling),
                      title: Text(l.native,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.of(context).textPrimary)),
                      trailing: selected
                          ? Icon(Icons.check_rounded,
                              color: AppColors.primary)
                          : null,
                      onTap: () {
                        langProv.setLanguage(l.code);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Theme toggle card ─────────────────────────────────────────────────────────

class _ThemeToggleCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();
    final isDark = themeProv.isDark;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.of(context).divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        leading: Icon(
          isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
          color: AppColors.primary,
        ),
        title: Text(
          isDark ? 'Mode sombre' : 'Mode clair',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.of(context).textPrimary,
          ),
        ),
        subtitle: Text(
          isDark ? 'Appuyer pour passer en mode clair' : 'Appuyer pour passer en mode sombre',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.of(context).textSecondary,
          ),
        ),
        trailing: Switch(
          value: isDark,
          onChanged: (_) => context.read<ThemeProvider>().toggle(),
          activeThumbColor: AppColors.primary,
        ),
        onTap: () => context.read<ThemeProvider>().toggle(),
      ),
    ).animate(delay: const Duration(milliseconds: 260)).fade(duration: 400.ms).slideY(begin: 0.08, end: 0);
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
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.of(context).divider),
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
          Text(title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.of(context).textPrimary,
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
          style: TextStyle(
              fontSize: 14, color: AppColors.of(context).textSecondary)),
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
    final t = Tr.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.admin_panel_settings_outlined,
                color: AppColors.primary, size: 18),
            SizedBox(width: 8),
            Text('Administration',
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
                  : Icon(Icons.restaurant_menu_rounded),
              label: Text(_loading
                  ? t.loading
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
            style: TextStyle(
                fontSize: 11, color: AppColors.of(context).textSecondary)),
        Text(value,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600)),
      ]),
    ]);
  }
}
