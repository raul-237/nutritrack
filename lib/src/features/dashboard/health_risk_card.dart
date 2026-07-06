import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/providers/inbox_provider.dart';
import '../../core/services/health_risk_service.dart';
import '../../core/models/meal_model.dart';
import '../../core/theme.dart';

class HealthRiskCard extends StatefulWidget {
  final DaySummary today;

  const HealthRiskCard({super.key, required this.today});

  @override
  State<HealthRiskCard> createState() => _HealthRiskCardState();
}

class _HealthRiskCardState extends State<HealthRiskCard> {
  bool _expanded = false;
  String _lastPushedDate = '';

  @override
  Widget build(BuildContext context) {
    final risks = HealthRiskService.analyze(widget.today);
    final overall = HealthRiskService.overallLevel(risks);

    // Envoie les risques graves/modérés dans l'inbox (une fois par jour)
    if (risks.isNotEmpty && overall != RiskLevel.none) {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      if (_lastPushedDate != today) {
        _lastPushedDate = today;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final inbox = context.read<InboxProvider>();
          for (final r in risks.take(3)) {
            inbox.addHealthRisk(r.disease, r.reason);
          }
        });
      }
    }

    // N'affiche rien si aucun risque et que l'utilisateur n'a pas mangé
    if (widget.today.totalCalories < 50) return const SizedBox.shrink();

    final (headerColor, bgColor, icon, label) = _levelStyle(overall);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: headerColor.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: headerColor.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── En-tête cliquable ───────────────────────────────────────────────
          InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: headerColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Analyse de santé',
                          style: TextStyle(
                            color: AppColors.of(context).textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          risks.isEmpty
                              ? 'Aucun risque détecté aujourd\'hui'
                              : label,
                          style: TextStyle(
                            color: headerColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (risks.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${risks.length} alerte${risks.length > 1 ? 's' : ''}',
                        style: TextStyle(
                          color: headerColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.of(context).textSecondary,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),

          // ── Contenu déroulant ───────────────────────────────────────────────
          if (_expanded) ...[
            Divider(
              height: 1,
              color: headerColor.withValues(alpha: 0.18),
              indent: 18,
              endIndent: 18,
            ),
            if (risks.isEmpty)
              _GoodHealthBanner()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                itemCount: risks.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) =>
                    _RiskTile(risk: risks[i])
                        .animate(delay: Duration(milliseconds: i * 60))
                        .fade(duration: 300.ms)
                        .slideY(begin: 0.07, end: 0),
              ),
          ],
        ],
      ),
    )
        .animate()
        .fade(duration: 500.ms)
        .slideY(begin: 0.1, end: 0);
  }

  static (Color, Color, IconData, String) _levelStyle(RiskLevel level) {
    switch (level) {
      case RiskLevel.high:
        return (
          AppColors.red,
          AppColors.red.withValues(alpha: 0.12),
          Icons.warning_amber_rounded,
          'Risques élevés détectés — consultez un professionnel',
        );
      case RiskLevel.moderate:
        return (
          AppColors.orange,
          AppColors.orange.withValues(alpha: 0.12),
          Icons.info_outline_rounded,
          'Quelques déséquilibres nutritionnels détectés',
        );
      case RiskLevel.low:
        return (
          const Color(0xFFF5D76E),
          const Color(0xFFF5D76E).withValues(alpha: 0.12),
          Icons.report_gmailerrorred_outlined,
          'Légère insuffisance nutritionnelle',
        );
      case RiskLevel.none:
        return (
          AppColors.primary,
          AppColors.primary.withValues(alpha: 0.12),
          Icons.verified_outlined,
          'Alimentation équilibrée aujourd\'hui',
        );
    }
  }
}

// ── Tuile d'un risque individuel ───────────────────────────────────────────────
class _RiskTile extends StatelessWidget {
  final HealthRisk risk;
  const _RiskTile({required this.risk});

  @override
  Widget build(BuildContext context) {
    final color = _color(risk.level);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Maladie + badge niveau
          Row(
            children: [
              Icon(_icon(risk.level), color: color, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  risk.disease,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _levelLabel(risk.level),
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Raison
          Text(
            risk.reason,
            style: TextStyle(
              color: AppColors.of(context).textSecondary,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          // Recommandation
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lightbulb_outline_rounded,
                  color: AppColors.primary, size: 13),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  risk.recommendation,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Color _color(RiskLevel l) {
    switch (l) {
      case RiskLevel.high:     return AppColors.red;
      case RiskLevel.moderate: return AppColors.orange;
      case RiskLevel.low:      return const Color(0xFFF5D76E);
      case RiskLevel.none:     return AppColors.primary;
    }
  }

  static IconData _icon(RiskLevel l) {
    switch (l) {
      case RiskLevel.high:     return Icons.warning_amber_rounded;
      case RiskLevel.moderate: return Icons.info_outline_rounded;
      case RiskLevel.low:      return Icons.report_problem_outlined;
      case RiskLevel.none:     return Icons.check_circle_outline_rounded;
    }
  }

  static String _levelLabel(RiskLevel l) {
    switch (l) {
      case RiskLevel.high:     return 'ÉLEVÉ';
      case RiskLevel.moderate: return 'MODÉRÉ';
      case RiskLevel.low:      return 'FAIBLE';
      case RiskLevel.none:     return 'OK';
    }
  }
}

// ── Bannière bonne santé ───────────────────────────────────────────────────────
class _GoodHealthBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.22)),
        ),
        child: Row(
          children: [
            Icon(Icons.verified_outlined,
                color: AppColors.primary, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Excellente journée nutritionnelle !',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Vos apports sont bien équilibrés. Continuez ainsi pour préserver votre santé.',
                    style: TextStyle(
                      color: AppColors.of(context).textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
