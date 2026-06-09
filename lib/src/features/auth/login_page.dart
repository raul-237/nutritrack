import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/widgets/app_background.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (ok) {
      context.go(auth.isProfileComplete ? kRouteDashboard : kRouteProfileSetup);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 52),

                // ── Logo ────────────────────────────────────────────────────
                const Center(child: _AuthLogo())
                    .animate()
                    .scale(
                      begin: const Offset(0.7, 0.7),
                      duration: 600.ms,
                      curve: Curves.elasticOut,
                    )
                    .fade(duration: 350.ms),

                const SizedBox(height: 36),

                // ── Greeting ─────────────────────────────────────────────────
                Text(
                  'Bon retour !',
                  style: Theme.of(context).textTheme.headlineMedium,
                )
                    .animate(delay: 150.ms)
                    .fade(duration: 400.ms)
                    .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),

                const SizedBox(height: 4),

                Text(
                  'Connectez-vous pour suivre votre alimentation',
                  style: Theme.of(context).textTheme.bodyMedium,
                )
                    .animate(delay: 200.ms)
                    .fade(duration: 400.ms),

                const SizedBox(height: 28),

                // ── Glass form card ───────────────────────────────────────────
                _GlassCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Email
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: const InputDecoration(
                            labelText: 'Adresse e-mail',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) =>
                              (v == null || !v.contains('@'))
                                  ? 'E-mail invalide'
                                  : null,
                        )
                            .animate(delay: 260.ms)
                            .fade(duration: 400.ms)
                            .slideX(begin: -0.06, end: 0),

                        const SizedBox(height: 16),

                        // Password
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Mot de passe',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Requis' : null,
                        )
                            .animate(delay: 320.ms)
                            .fade(duration: 400.ms)
                            .slideX(begin: -0.06, end: 0),

                        // Error banner
                        Consumer<AuthProvider>(
                          builder: (context, auth, child) =>
                              auth.error != null
                                  ? Padding(
                                      padding:
                                          const EdgeInsets.only(top: 14),
                                      child: _ErrorBanner(auth.error!),
                                    )
                                  : const SizedBox.shrink(),
                        ),

                        const SizedBox(height: 24),

                        // Submit
                        Consumer<AuthProvider>(
                          builder: (context, auth, child) =>
                              _GlowButton(
                            onPressed: auth.loading ? null : _submit,
                            loading: auth.loading,
                            label: 'Se connecter',
                            icon: Icons.login_rounded,
                          ),
                        )
                            .animate(delay: 400.ms)
                            .fade(duration: 400.ms)
                            .slideY(
                                begin: 0.2,
                                end: 0,
                                curve: Curves.easeOut),
                      ],
                    ),
                  ),
                )
                    .animate(delay: 220.ms)
                    .fade(duration: 500.ms)
                    .slideY(begin: 0.1, end: 0),

                const SizedBox(height: 24),

                // ── Register link ─────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Pas encore de compte ?',
                        style: Theme.of(context).textTheme.bodyMedium),
                    TextButton(
                      onPressed: () => context.go(kRouteRegister),
                      child: const Text('Créer un compte'),
                    ),
                  ],
                ).animate(delay: 500.ms).fade(),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Register page ─────────────────────────────────────────────────────────────

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
        _nameCtrl.text.trim(), _emailCtrl.text.trim(), _passCtrl.text);
    if (!mounted) return;
    if (ok) context.go(kRouteProfileSetup);
  }

  Widget _field({
    required TextEditingController ctrl,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
    TextInputAction action = TextInputAction.next,
    required int delay,
    String? Function(String?)? validator,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      textInputAction: action,
      obscureText: obscure,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
      ),
      validator: validator,
    )
        .animate(delay: Duration(milliseconds: delay))
        .fade(duration: 400.ms)
        .slideX(begin: -0.06, end: 0, curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 36),

                // Back button + logo row
                Row(children: [
                  GestureDetector(
                    onTap: () => context.go(kRouteLogin),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.09)),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: AppColors.textSecondary, size: 16),
                    ),
                  ),
                  const Spacer(),
                  const _AuthLogo(compact: true),
                  const Spacer(),
                  const SizedBox(width: 40), // balance
                ])
                    .animate()
                    .fade(duration: 400.ms),

                const SizedBox(height: 28),

                Text(
                  'Créer mon compte',
                  style: Theme.of(context).textTheme.headlineMedium,
                )
                    .animate(delay: 120.ms)
                    .fade(duration: 400.ms)
                    .slideY(begin: 0.2, end: 0),

                const SizedBox(height: 4),

                Text(
                  'Renseignez vos informations pour commencer',
                  style: Theme.of(context).textTheme.bodyMedium,
                ).animate(delay: 160.ms).fade(),

                const SizedBox(height: 24),

                _GlassCard(
                  child: Form(
                    key: _formKey,
                    child: Column(children: [
                      _field(
                        ctrl: _nameCtrl,
                        label: 'Prénom & Nom',
                        icon: Icons.person_outline_rounded,
                        capitalization: TextCapitalization.words,
                        delay: 200,
                        validator: (v) =>
                            (v == null || v.trim().length < 2)
                                ? 'Nom trop court'
                                : null,
                      ),

                      const SizedBox(height: 14),

                      _field(
                        ctrl: _emailCtrl,
                        label: 'Adresse e-mail',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        delay: 250,
                        validator: (v) =>
                            (v == null || !v.contains('@'))
                                ? 'E-mail invalide'
                                : null,
                      ),

                      const SizedBox(height: 14),

                      _field(
                        ctrl: _passCtrl,
                        label: 'Mot de passe',
                        icon: Icons.lock_outline_rounded,
                        obscure: _obscure,
                        delay: 300,
                        suffix: IconButton(
                          icon: Icon(_obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                        validator: (v) =>
                            (v == null || v.length < 6)
                                ? 'Minimum 6 caractères'
                                : null,
                      ),

                      const SizedBox(height: 14),

                      _field(
                        ctrl: _confirmCtrl,
                        label: 'Confirmer le mot de passe',
                        icon: Icons.lock_outline_rounded,
                        obscure: _obscure,
                        action: TextInputAction.done,
                        delay: 350,
                        validator: (v) => v != _passCtrl.text
                            ? 'Les mots de passe ne correspondent pas'
                            : null,
                      ),

                      // Error
                      Consumer<AuthProvider>(
                        builder: (context, auth, child) =>
                            auth.error != null
                                ? Padding(
                                    padding:
                                        const EdgeInsets.only(top: 14),
                                    child: _ErrorBanner(auth.error!),
                                  )
                                : const SizedBox.shrink(),
                      ),

                      const SizedBox(height: 24),

                      Consumer<AuthProvider>(
                        builder: (context, auth, child) =>
                            _GlowButton(
                          onPressed: auth.loading ? null : _submit,
                          loading: auth.loading,
                          label: "S'inscrire",
                          icon: Icons.person_add_rounded,
                        ),
                      )
                          .animate(delay: 420.ms)
                          .fade(duration: 400.ms)
                          .slideY(begin: 0.2, end: 0),
                    ]),
                  ),
                )
                    .animate(delay: 180.ms)
                    .fade(duration: 500.ms)
                    .slideY(begin: 0.1, end: 0),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Déjà un compte ?',
                        style: Theme.of(context).textTheme.bodyMedium),
                    TextButton(
                      onPressed: () => context.go(kRouteLogin),
                      child: const Text('Se connecter'),
                    ),
                  ],
                ).animate(delay: 520.ms).fade(),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared auth widgets ───────────────────────────────────────────────────────

class _AuthLogo extends StatelessWidget {
  final bool compact;
  const _AuthLogo({this.compact = false});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 48.0 : 70.0;
    final fontSize = compact ? 18.0 : 22.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: size,
          width: size + 20,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(
                  colors: [Color(0xFF1A6B4E), Color(0xFF3FD9A0)],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ).createShader(b),
                child: Text(
                  'N',
                  style: TextStyle(
                    fontSize: size,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: size * 0.1,
                child: Icon(
                  Icons.eco_rounded,
                  color: const Color(0xFF56E0A8),
                  size: size * 0.42,
                  shadows: [
                    Shadow(
                      color: const Color(0xFF3FD9A0).withValues(alpha: 0.5),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(children: [
              TextSpan(
                text: 'Nutri',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF3FD9A0),
                  letterSpacing: -0.3,
                ),
              ),
              TextSpan(
                text: 'Track',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
            ]),
          ),
        ],
      ],
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: child,
    );
  }
}

class _GlowButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool loading;
  final String label;
  final IconData icon;

  const _GlowButton({
    required this.onPressed,
    required this.loading,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final active = onPressed != null && !loading;
    return GestureDetector(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        decoration: BoxDecoration(
          gradient: active ? AppColors.primaryGradient : null,
          color: active ? null : AppColors.divider,
          borderRadius: BorderRadius.circular(16),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.45),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2.5),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner(this.message);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.red.withValues(alpha: 0.35)),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline_rounded,
            color: AppColors.red, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(message,
              style: const TextStyle(color: AppColors.red, fontSize: 13)),
        ),
      ]),
    ).animate().shake(duration: 400.ms);
  }
}
