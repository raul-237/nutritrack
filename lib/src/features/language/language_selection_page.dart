import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/providers/language_provider.dart';

// ── Language data ─────────────────────────────────────────────────────────────

class _LangData {
  final String code;
  final String native;
  final String inFrench;
  final String flag;
  const _LangData(this.code, this.native, this.inFrench, this.flag);
}

const _kLanguages = [
  _LangData('fr', 'Français',   'Français',  '🇫🇷'),
  _LangData('en', 'English',    'Anglais',   '🇬🇧'),
  _LangData('es', 'Español',    'Espagnol',  '🇪🇸'),
  _LangData('de', 'Deutsch',    'Allemand',  '🇩🇪'),
  _LangData('zh', '中文',        'Chinois',   '🇨🇳'),
  _LangData('ar', 'العربية',    'Arabe',     '🇸🇦'),
  _LangData('it', 'Italiano',   'Italien',   '🇮🇹'),
  _LangData('pt', 'Português',  'Portugais', '🇵🇹'),
];

const _kStartLabel = {
  'fr': 'Commencer',
  'en': 'Get Started',
  'es': 'Empezar',
  'de': 'Loslegen',
  'zh': '开始',
  'ar': 'ابدأ',
  'it': 'Inizia',
  'pt': 'Começar',
};

// ── Page ──────────────────────────────────────────────────────────────────────

class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({super.key});

  @override
  State<LanguageSelectionPage> createState() =>
      _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage>
    with SingleTickerProviderStateMixin {
  String? _selected;
  late final AnimationController _bgCtrl;
  late final CurvedAnimation _bgCurved;

  static const _bgDark = Color(0xFF060D1A);

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
    _bgCurved = CurvedAnimation(parent: _bgCtrl, curve: Curves.easeInOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _selected = context.read<LanguageProvider>().code);
    });
  }

  @override
  void dispose() {
    _bgCurved.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  void _onStart() {
    if (_selected == null) return;
    context.read<LanguageProvider>().setLanguage(_selected!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: Stack(
        children: [
          // ── Animated background ──────────────────────────────────────────
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _bgCurved,
              builder: (_, _) => CustomPaint(
                painter: _LangOrbsPainter(_bgCurved.value),
                child: const SizedBox.expand(),
              ),
            ),
          ),

          // ── Dot-grid overlay ─────────────────────────────────────────────
          CustomPaint(
            painter: _DotGridPainter(),
            child: const SizedBox.expand(),
          ),

          // ── Content ──────────────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 48),

                        // Logo
                        const _NutriLogo()
                            .animate()
                            .scale(
                              begin: const Offset(0.6, 0.6),
                              duration: 700.ms,
                              curve: Curves.elasticOut,
                            )
                            .fade(duration: 400.ms),

                        const SizedBox(height: 40),

                        // Section label
                        Column(children: [
                          Text(
                            'Choisissez votre langue',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Choose your language',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.35),
                              fontSize: 12,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ])
                            .animate(delay: 400.ms)
                            .fade(duration: 400.ms)
                            .slideY(begin: 0.2, end: 0),

                        const SizedBox(height: 24),

                        // Language grid
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 2.2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: _kLanguages.length,
                          itemBuilder: (ctx, i) {
                            final lang = _kLanguages[i];
                            final sel = _selected == lang.code;
                            return _LangCard(
                              lang: lang,
                              selected: sel,
                              onTap: () =>
                                  setState(() => _selected = lang.code),
                            )
                                .animate(
                                    delay: Duration(
                                        milliseconds: 500 + 55 * i))
                                .fade(duration: 300.ms)
                                .slideY(begin: 0.15, end: 0);
                          },
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),

                // ── CTA ────────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: _StartButton(
                    selected: _selected,
                    onTap: _onStart,
                  )
                      .animate(delay: 900.ms)
                      .fade(duration: 400.ms)
                      .slideY(begin: 0.2, end: 0),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Background painter ────────────────────────────────────────────────────────
// Draws orbs on canvas — no widget tree rebuild per frame.

class _LangOrbsPainter extends CustomPainter {
  final double t;
  const _LangOrbsPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Orb 1 – teal, top-left (was: size 320, top=-80+24t, left=-60+16t)
    _draw(canvas,
        center: Offset(100 + 16 * t, 80 + 24 * t),
        radius: 160,
        color: const Color(0xFF3FD9A0),
        alpha: 0.14);
    // Orb 2 – amber, bottom-right (was: size 260, bottom=-60-20t, right=-40+20t)
    _draw(canvas,
        center: Offset(size.width - 90 - 20 * t, size.height - 70 + 20 * t),
        radius: 130,
        color: const Color(0xFFF09058),
        alpha: 0.09);
    // Orb 3 – blue, mid-right (was: size 180, top=h*0.4+30t, right=30-16t)
    _draw(canvas,
        center: Offset(
            size.width - 120 + 16 * t, size.height * 0.4 + 90 + 30 * t),
        radius: 90,
        color: const Color(0xFF4A90D9),
        alpha: 0.07);
  }

  void _draw(Canvas canvas,
      {required Offset center,
      required double radius,
      required Color color,
      required double alpha}) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), Colors.transparent],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(_LangOrbsPainter old) => old.t != t;
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.028)
      ..style = PaintingStyle.fill;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── Logo ──────────────────────────────────────────────────────────────────────

class _NutriLogo extends StatelessWidget {
  const _NutriLogo();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Logo mark
        SizedBox(
          width: 140,
          height: 110,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Three gauge indicators above
              Positioned(
                top: 0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _GaugeDot(color: const Color(0xFFF09058)),
                    _DotLine(),
                    _GaugeDot(color: const Color(0xFF3FD9A0)),
                    _DotLine(),
                    _GaugeDot(color: const Color(0xFF4A90D9)),
                  ],
                ),
              ),
              // "N" with gradient
              Positioned(
                bottom: 0,
                left: 10,
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFF1A6B4E), Color(0xFF3FD9A0)],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ).createShader(bounds),
                  child: const Text(
                    'N',
                    style: TextStyle(
                      fontSize: 96,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
              // Leaf icon
              Positioned(
                right: 6,
                top: 22,
                child: Icon(
                  Icons.eco_rounded,
                  color: const Color(0xFF56E0A8),
                  size: 44,
                  shadows: [
                    Shadow(
                      color: const Color(0xFF3FD9A0).withValues(alpha: 0.6),
                      blurRadius: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // "NutriTrack" wordmark
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'Nutri',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF3FD9A0),
                  letterSpacing: -0.5,
                ),
              ),
              TextSpan(
                text: 'Track',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Tagline
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 18,
                height: 1,
                color: const Color(0xFF3FD9A0).withValues(alpha: 0.45)),
            const SizedBox(width: 8),
            Text(
              'MANGEZ MIEUX, VIVEZ MIEUX',
              style: TextStyle(
                fontSize: 9.5,
                letterSpacing: 2.0,
                color: const Color(0xFF3FD9A0).withValues(alpha: 0.65),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            Container(
                width: 18,
                height: 1,
                color: const Color(0xFF3FD9A0).withValues(alpha: 0.45)),
          ],
        ),
      ],
    );
  }
}

class _GaugeDot extends StatelessWidget {
  final Color color;
  const _GaugeDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.8), width: 1.5),
      ),
      child: Center(
        child: Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}

class _DotLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 1,
      color: Colors.white.withValues(alpha: 0.15),
    );
  }
}

// ── Language card ─────────────────────────────────────────────────────────────

class _LangCard extends StatelessWidget {
  final _LangData lang;
  final bool selected;
  final VoidCallback onTap;

  const _LangCard({
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF3FD9A0).withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? const Color(0xFF3FD9A0)
                : Colors.white.withValues(alpha: 0.08),
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color:
                        const Color(0xFF3FD9A0).withValues(alpha: 0.22),
                    blurRadius: 18,
                    spreadRadius: 0,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Text(lang.flag,
                style: const TextStyle(fontSize: 22),
                textScaler: TextScaler.noScaling),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    lang.native,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? const Color(0xFF3FD9A0)
                          : Colors.white.withValues(alpha: 0.92),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    lang.inFrench,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.38),
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF3FD9A0),
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 12),
              ),
          ],
        ),
      ),
    );
  }
}

// ── CTA button ────────────────────────────────────────────────────────────────

class _StartButton extends StatelessWidget {
  final String? selected;
  final VoidCallback onTap;

  const _StartButton({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = selected != null;
    final label = active
        ? (_kStartLabel[selected] ?? 'Commencer')
        : 'Commencer · Get Started';

    return GestureDetector(
      onTap: active ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        height: 58,
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [Color(0xFF1A7A5A), Color(0xFF3FD9A0)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: active ? null : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active
                ? Colors.transparent
                : Colors.white.withValues(alpha: 0.12),
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: const Color(0xFF3FD9A0).withValues(alpha: 0.38),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: active
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.3),
                fontWeight: FontWeight.w700,
                fontSize: 16,
                letterSpacing: 0.4,
              ),
            ),
            if (active) ...[
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}
