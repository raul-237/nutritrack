import '../models/meal_model.dart';

enum RiskLevel { none, low, moderate, high }

class HealthRisk {
  final String disease;
  final String reason;
  final String recommendation;
  final RiskLevel level;

  const HealthRisk({
    required this.disease,
    required this.reason,
    required this.recommendation,
    required this.level,
  });
}

class HealthRiskAssessment {
  final List<HealthRisk> risks;
  final int activeDays;
  final int mealCount;
  final bool hasEnoughData;

  const HealthRiskAssessment({
    required this.risks,
    required this.activeDays,
    required this.mealCount,
    required this.hasEnoughData,
  });
}

class HealthRiskService {
  static const int minBehaviorDays = 3;
  static const int minBehaviorMeals = 6;

  /// Analyse le comportement alimentaire recent plutot qu'un repas isole.
  static HealthRiskAssessment analyzeBehavior(List<DaySummary> summaries) {
    final activeDays = summaries
        .where((s) => s.mealCount > 0 && s.totalCalories >= 400)
        .toList();
    final mealCount =
        activeDays.fold<int>(0, (sum, day) => sum + day.mealCount);

    final hasEnoughData = activeDays.length >= minBehaviorDays &&
        mealCount >= minBehaviorMeals;

    if (!hasEnoughData) {
      return HealthRiskAssessment(
        risks: const [],
        activeDays: activeDays.length,
        mealCount: mealCount,
        hasEnoughData: false,
      );
    }

    final behaviorSummary = _averageSummary(activeDays, mealCount);
    final risks = analyze(behaviorSummary)
        .map((risk) => HealthRisk(
              disease: risk.disease,
              reason:
                  'Moyenne sur ${activeDays.length} jours actifs : ${risk.reason}',
              recommendation: risk.recommendation,
              level: risk.level,
            ))
        .toList();

    return HealthRiskAssessment(
      risks: risks,
      activeDays: activeDays.length,
      mealCount: mealCount,
      hasEnoughData: true,
    );
  }

  static DaySummary _averageSummary(
    List<DaySummary> activeDays,
    int mealCount,
  ) {
    final days = activeDays.length;
    final totalCalories =
        activeDays.fold<double>(0, (sum, d) => sum + d.totalCalories) / days;
    final totalProteins =
        activeDays.fold<double>(0, (sum, d) => sum + d.totalProteins) / days;
    final totalCarbs =
        activeDays.fold<double>(0, (sum, d) => sum + d.totalCarbs) / days;
    final totalFats =
        activeDays.fold<double>(0, (sum, d) => sum + d.totalFats) / days;
    final targetCalories =
        activeDays.fold<double>(0, (sum, d) => sum + d.targetCalories) / days;
    final progressPct = targetCalories > 0
        ? (totalCalories / targetCalories * 100).clamp(0, 100).toDouble()
        : 0.0;

    return DaySummary(
      date: 'behavior',
      totalCalories: totalCalories,
      totalProteins: totalProteins,
      totalCarbs: totalCarbs,
      totalFats: totalFats,
      targetCalories: targetCalories,
      progressPct: progressPct,
      mealCount: mealCount,
    );
  }

  /// Analyses la journée nutritionnelle et retourne la liste des risques
  /// sanitaires détectés, triés du plus grave au moins grave.
  static List<HealthRisk> analyze(DaySummary summary) {
    if (summary.totalCalories < 50) return [];

    final risks  = <HealthRisk>[];
    final cal    = summary.totalCalories;
    final prot   = summary.totalProteins;
    final carbs  = summary.totalCarbs;
    final fats   = summary.totalFats;
    final target = summary.targetCalories;

    // Pourcentage de calories par macro
    final fatPct  = cal > 0 ? (fats  * 9 / cal) : 0.0;
    final carbPct = cal > 0 ? (carbs * 4 / cal) : 0.0;
    final protPct = cal > 0 ? (prot  * 4 / cal) : 0.0;

    // Les ratios macros ne sont fiables qu'à partir d'un apport calorique
    // suffisant (≥ 400 kcal). En dessous, un fruit ou une collation seule
    // afficherait 100 % glucides, ce qui n'est pas représentatif de la journée.
    final hasRatioData = cal >= 400;

    // L'alerte de déficit n'a de sens qu'en fin de journée, quand au moins
    // la moitié des calories cibles ont été enregistrées.
    final hasDayData = target > 0 && cal >= target * 0.50;

    // ── 1. Excès calorique ────────────────────────────────────────────────────
    if (target > 0) {
      final ratio = cal / target;

      if (ratio > 1.50) {
        risks.add(HealthRisk(
          disease: 'Obésité & Syndrome métabolique',
          reason:
              'Votre apport calorique dépasse +${((ratio - 1) * 100).toStringAsFixed(0)}% de vos besoins journaliers.',
          recommendation:
              'Réduisez les portions et évitez les aliments ultra-transformés.',
          level: RiskLevel.high,
        ));
        risks.add(const HealthRisk(
          disease: 'Maladies cardiovasculaires',
          reason:
              'Un excès calorique chronique élève la pression artérielle et le mauvais cholestérol.',
          recommendation:
              'Privilégiez les légumes, protéines maigres et graisses insaturées.',
          level: RiskLevel.high,
        ));
      } else if (ratio > 1.25) {
        risks.add(HealthRisk(
          disease: 'Surpoids & Diabète de type 2',
          reason:
              'Apport calorique supérieur de +${((ratio - 1) * 100).toStringAsFixed(0)}% aux besoins — risque d\'accumulation de graisses.',
          recommendation:
              'Réduisez les sucres rapides et les graisses saturées.',
          level: RiskLevel.moderate,
        ));
      }

      // Déficit : seulement quand la moitié de la journée est loggée
      if (hasDayData && ratio < 0.60) {
        risks.add(HealthRisk(
          disease: 'Malnutrition & Anémie',
          reason:
              'Seulement ${(ratio * 100).toStringAsFixed(0)}% de vos besoins couverts — apport insuffisant.',
          recommendation:
              'Augmentez vos apports avec des aliments riches en fer, vitamines et protéines.',
          level: RiskLevel.moderate,
        ));
      }
    }

    // ── 2. Excès de lipides ───────────────────────────────────────────────────
    if (hasRatioData && fatPct > 0.40) {
      risks.add(HealthRisk(
        disease: 'Hypercholestérolémie & Athérosclérose',
        reason:
            'Les lipides représentent ${(fatPct * 100).toStringAsFixed(0)}% de vos calories (recommandé < 35%).',
        recommendation:
            'Remplacez les graisses saturées (friture, charcuterie) par des graisses insaturées (avocat, noix, huile d\'olive).',
        level: fatPct > 0.50 ? RiskLevel.high : RiskLevel.moderate,
      ));
    }

    if (hasRatioData && fatPct > 0.45) {
      risks.add(const HealthRisk(
        disease: 'Pancréatite',
        reason:
            'Un excès de graisses peut surcharger le pancréas et provoquer une inflammation.',
        recommendation:
            'Réduisez drastiquement les aliments frits et les viandes grasses.',
        level: RiskLevel.moderate,
      ));
    }

    // ── 3. Excès de glucides ──────────────────────────────────────────────────
    if (hasRatioData && carbPct > 0.65) {
      risks.add(HealthRisk(
        disease: 'Diabète de type 2 & Résistance à l\'insuline',
        reason:
            'Les glucides représentent ${(carbPct * 100).toStringAsFixed(0)}% de vos calories — excès de sucres.',
        recommendation:
            'Préférez les glucides complexes (céréales complètes, légumineuses) aux sucres simples.',
        level: RiskLevel.moderate,
      ));
    }

    // ── 4. Manque de protéines ────────────────────────────────────────────────
    if (hasRatioData && protPct < 0.10 && cal > 500) {
      risks.add(HealthRisk(
        disease: 'Dénutrition protéique & Faiblesse immunitaire',
        reason:
            'Apport en protéines très faible : ${(protPct * 100).toStringAsFixed(0)}% des calories (recommandé ≥ 15%).',
        recommendation:
            'Intégrez davantage de légumineuses, viandes maigres, œufs ou produits laitiers.',
        level: RiskLevel.low,
      ));
    }

    // ── 5. Stéatose hépatique (graisse + peu de protéines) ────────────────────
    if (hasRatioData && fatPct > 0.40 && protPct < 0.12) {
      risks.add(const HealthRisk(
        disease: 'Stéatose hépatique (foie gras non alcoolique)',
        reason:
            'La combinaison graisses élevées + protéines insuffisantes surcharge le foie.',
        recommendation:
            'Augmentez les protéines maigres et réduisez les graisses saturées.',
        level: RiskLevel.moderate,
      ));
    }

    // ── 6. Hypertension ───────────────────────────────────────────────────────
    if (hasRatioData && cal > 3500 && fatPct > 0.35) {
      risks.add(const HealthRisk(
        disease: 'Hypertension artérielle',
        reason:
            'Un apport très élevé en calories et en graisses favorise l\'hypertension.',
        recommendation:
            'Réduisez le sel, les graisses saturées et augmentez fruits et légumes.',
        level: RiskLevel.moderate,
      ));
    }

    // Tri du plus grave au moins grave
    risks.sort((a, b) => b.level.index.compareTo(a.level.index));
    return risks;
  }

  /// Niveau de risque global de la journée
  static RiskLevel overallLevel(List<HealthRisk> risks) {
    if (risks.isEmpty) return RiskLevel.none;
    return risks.first.level;
  }
}
