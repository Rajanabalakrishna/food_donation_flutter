// ═══════════════════════════════════════════════════════════════════════
// donor_login_screen.dart
// Neumorphic / Claymorphic Login – FoodShare
// ───────────────────────────────────────────────────────────────────────
// Add to pubspec.yaml:
//   google_fonts: ^6.2.1
// ═══════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'package:google_fonts/google_fonts.dart';
import 'package:food_donate/Auth/services/auth_services.dart';
import 'package:food_donate/Auth/signUp_screen.dart';

// ─────────────────────────────────────────────────────────────────────
//  DESIGN TOKENS  (mirrors the HTML/Tailwind colour‑system exactly)
// ─────────────────────────────────────────────────────────────────────
class _Clr {
  _Clr._();

  // Primary
  static const primary = Color(0xFF005DA7);
  static const primaryContainer = Color(0xFF2976C7);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryFixed = Color(0xFFD4E3FF);
  static const primaryFixedDim = Color(0xFFA4C9FF);
  static const onPrimaryContainer = Color(0xFFFDFCFF);
  static const onPrimaryFixed = Color(0xFF001C39);

  // Secondary
  static const secondary = Color(0xFF006B58);
  static const secondaryContainer = Color(0xFF67F7D5);
  static const onSecondaryContainer = Color(0xFF00705C);
  static const secondaryFixed = Color(0xFF6BFAD8);
  static const secondaryFixedDim = Color(0xFF48DDBC);

  // Tertiary
  static const tertiary = Color(0xFF864A53);
  static const tertiaryContainer = Color(0xFFA3626B);

  // Surfaces
  static const surface = Color(0xFFF6FAFE);
  static const surfaceDim = Color(0xFFD6DADE);
  static const surfaceContainer = Color(0xFFEAEEF2);
  static const surfaceContainerHigh = Color(0xFFE4E9ED);
  static const surfaceContainerHighest = Color(0xFFDFE3E7);
  static const surfaceContainerLow = Color(0xFFF0F4F8);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFDFE3E7);

  // Content
  static const onSurface = Color(0xFF171C1F);
  static const onSurfaceVariant = Color(0xFF414751);
  static const outline = Color(0xFF717783);
  static const outlineVariant = Color(0xFFC1C7D3);

  // Error
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  // Inverse
  static const inverseSurface = Color(0xFF2C3134);
  static const inverseOnSurface = Color(0xFFEDF1F5);
  static const inversePrimary = Color(0xFFA4C9FF);
}

// ─────────────────────────────────────────────────────────────────────
//  DECORATION HELPERS
// ─────────────────────────────────────────────────────────────────────

/// Neumorphic *elevated* decoration (raised look).
BoxDecoration _neumorphicElevated({double r = 16, Color? color}) =>
    BoxDecoration(
      color: color ?? _Clr.surface,
      borderRadius: BorderRadius.circular(r),
      boxShadow: [
        BoxShadow(
          color: _Clr.surfaceDim.withOpacity(0.65),
          blurRadius: 12,
          offset: const Offset(6, 6),
        ),
        const BoxShadow(
          color: _Clr.surfaceContainerLowest,
          blurRadius: 12,
          offset: Offset(-6, -6),
        ),
      ],
    );

/// Claymorphic primary gradient (button / accent).
BoxDecoration _claymorphicPrimary({double r = 16}) => BoxDecoration(
  borderRadius: BorderRadius.circular(r),
  gradient: const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_Clr.primary, _Clr.primaryContainer],
  ),
  boxShadow: [
    BoxShadow(
      color: _Clr.primary.withOpacity(0.25),
      blurRadius: 32,
      offset: const Offset(8, 16),
    ),
  ],
  border: Border.all(color: Colors.white.withOpacity(0.1)),
);

/// Claymorphic secondary (small tag / icon holder).
BoxDecoration _claymorphicSecondary({double r = 12}) => BoxDecoration(
  color: _Clr.secondaryContainer,
  borderRadius: BorderRadius.circular(r),
  boxShadow: [
    BoxShadow(
      color: _Clr.secondary.withOpacity(0.15),
      blurRadius: 24,
      offset: const Offset(6, 12),
    ),
  ],
);

// ═══════════════════════════════════════════════════════════════════════
//  LOGIN SCREEN
// ═══════════════════════════════════════════════════════════════════════

class DonorLoginScreen extends StatefulWidget {
  static const String routeName = "/login-Screen";
  const DonorLoginScreen({super.key});

  @override
  State<DonorLoginScreen> createState() => _DonorLoginScreenState();
}

class _DonorLoginScreenState extends State<DonorLoginScreen>
    with SingleTickerProviderStateMixin {
  // ── state ──────────────────────────────────────
  bool _obscure = true;
  bool _loading = false;
  bool _pressed = false; // for button scale feedback

  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  final _auth = AuthService();

  // ── lifecycle ──────────────────────────────────
  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _anim.dispose();
    super.dispose();
  }

  // ── auth ───────────────────────────────────────
  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    _auth.signInUser(
      context: context,
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
    );
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  // ── typography helpers ─────────────────────────
  TextStyle _headline(double s, {FontWeight w = FontWeight.w800, Color? c}) =>
      GoogleFonts.plusJakartaSans(
          fontSize: s,
          fontWeight: w,
          color: c ?? _Clr.onSurface,
          letterSpacing: -0.3);

  TextStyle _body(double s, {FontWeight w = FontWeight.w500, Color? c}) =>
      GoogleFonts.inter(fontSize: s, fontWeight: w, color: c ?? _Clr.onSurface);

  // ── build ──────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _Clr.surface,
        body: Stack(
          children: [
            _bgAccents(),
            SafeArea(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        _header(),
                        const SizedBox(height: 44),
                        _welcome(),
                        const SizedBox(height: 28),
                        _donorCard(),
                        const SizedBox(height: 36),
                        _form(),
                        const SizedBox(height: 4),
                        _forgot(),
                        const SizedBox(height: 28),
                        _loginButton(),
                        const SizedBox(height: 30),
                        _divider(),
                        const SizedBox(height: 22),
                        _socialRow(),
                        const SizedBox(height: 36),
                        _infoCards(),
                        const SizedBox(height: 36),
                        _signUpLink(),
                        const SizedBox(height: 36),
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

  // ─────────────────────────────────────────────
  //  BACKGROUND ACCENT BLURS
  // ─────────────────────────────────────────────
  Widget _bgAccents() => Stack(children: [
    Positioned(
      bottom: -100,
      left: -100,
      child: _blurOrb(_Clr.primaryFixed, 300),
    ),
    Positioned(
      top: -100,
      right: -100,
      child: _blurOrb(_Clr.secondaryFixed, 300),
    ),
  ]);

  Widget _blurOrb(Color c, double size) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [
          c.withOpacity(0.18),
          c.withOpacity(0.0),
        ]),
      ),
    ),
  );

  // ─────────────────────────────────────────────
  //  HEADER  (logo + close)
  // ─────────────────────────────────────────────
  Widget _header() => Row(children: [
    Container(
      width: 40,
      height: 40,
      decoration: _claymorphicPrimary(r: 12),
      child: const Icon(Icons.volunteer_activism,
          color: _Clr.onPrimary, size: 20),
    ),
    const SizedBox(width: 12),
    Text("FoodShare", style: _headline(22, c: _Clr.primary)),
    const Spacer(),
    GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: 40,
        height: 40,
        decoration: _neumorphicElevated(r: 20),
        child: const Icon(Icons.close,
            color: _Clr.onSurfaceVariant, size: 20),
      ),
    ),
  ]);

  // ─────────────────────────────────────────────
  //  WELCOME TEXT
  // ─────────────────────────────────────────────
  Widget _welcome() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text("Welcome back", style: _headline(30)),
      const SizedBox(height: 6),
      Text("Sign in to continue your donations",
          style: _body(14, c: _Clr.onSurfaceVariant)),
    ],
  );

  // ─────────────────────────────────────────────
  //  DONOR PORTAL CARD  (neumorphic elevated)
  // ─────────────────────────────────────────────
  Widget _donorCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: _neumorphicElevated(),
    child: Row(children: [
      Container(
        width: 44,
        height: 44,
        decoration: _claymorphicSecondary(),
        child: const Icon(Icons.volunteer_activism_rounded,
            color: _Clr.onSecondaryContainer, size: 22),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Donor Portal",
                style: _headline(15, w: FontWeight.w700)),
            const SizedBox(height: 2),
            Text("Access your donation dashboard",
                style: _body(12, c: _Clr.onSurfaceVariant)),
          ],
        ),
      ),
      const Icon(Icons.arrow_forward_ios_rounded,
          color: _Clr.outlineVariant, size: 16),
    ]),
  );

  // ─────────────────────────────────────────────
  //  FORM
  // ─────────────────────────────────────────────
  Widget _form() => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label("EMAIL ADDRESS"),
        const SizedBox(height: 8),
        _recessedField(
          controller: _emailCtrl,
          hint: "alex@example.com",
          keyboard: TextInputType.emailAddress,
          action: TextInputAction.next,
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Enter your email';
            if (!RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$')
                .hasMatch(v.trim())) {
              return 'Enter a valid email address';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        _label("PASSWORD"),
        const SizedBox(height: 8),
        _recessedField(
          controller: _passCtrl,
          hint: "Enter your password",
          obscure: _obscure,
          action: TextInputAction.done,
          onSubmit: (_) => _signIn(),
          suffix: GestureDetector(
            onTap: () => setState(() => _obscure = !_obscure),
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(
                _obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: _Clr.outlineVariant,
                size: 22,
              ),
            ),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Enter your password';
            if (v.length < 6) return 'Must be at least 6 characters';
            return null;
          },
        ),
      ],
    ),
  );

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(left: 16),
    child: Text(
      t,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
        color: _Clr.onSurfaceVariant,
      ),
    ),
  );

  // ─────────────────────────────────────────────
  //  NEUMORPHIC RECESSED INPUT
  //  CSS: box‑shadow: inset 4px 4px 8px #d6dade,
  //                    inset -4px -4px 8px #ffffff;
  //  Simulated via a diagonal gradient overlay.
  // ─────────────────────────────────────────────
  Widget _recessedField({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    TextInputType? keyboard,
    TextInputAction? action,
    Widget? suffix,
    ValueChanged<String>? onSubmit,
    FormFieldValidator<String>? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: _Clr.surface,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE8ECF0), // ← darker  (simulates inset shadow)
            Color(0xFFF0F4F8), //    mid
            Color(0xFFFCFDFF), // ← lighter (simulates inset highlight)
          ],
          stops: [0.0, 0.4, 1.0],
        ),
        border: Border.all(color: _Clr.surfaceContainerHigh.withOpacity(0.5)),
      ),
      padding: const EdgeInsets.all(4),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        textInputAction: action,
        onFieldSubmitted: onSubmit,
        validator: validator,
        style: _body(14, w: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: _body(14, w: FontWeight.w500, c: _Clr.outlineVariant),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          errorStyle: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _Clr.error,
          ),
          suffixIcon: suffix,
          suffixIconConstraints:
          const BoxConstraints(minHeight: 22, minWidth: 22),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  FORGOT PASSWORD
  // ─────────────────────────────────────────────
  Widget _forgot() => Align(
    alignment: Alignment.centerRight,
    child: TextButton(
      onPressed: () {/* TODO */},
      style: TextButton.styleFrom(
        foregroundColor: _Clr.primary,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      ),
      child: Text("Forgot Password?",
          style: _headline(13, w: FontWeight.w700, c: _Clr.primary)),
    ),
  );

  // ─────────────────────────────────────────────
  //  LOGIN BUTTON (claymorphic primary)
  //  active:scale‑[0.98] reproduced with _pressed
  // ─────────────────────────────────────────────
  Widget _loginButton() => GestureDetector(
    onTapDown: (_) => setState(() => _pressed = true),
    onTapUp: (_) {
      setState(() => _pressed = false);
      if (!_loading) _signIn();
    },
    onTapCancel: () => setState(() => _pressed = false),
    child: AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 100),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: _claymorphicPrimary().copyWith(
          gradient: _loading
              ? LinearGradient(colors: [
            _Clr.primary.withOpacity(0.55),
            _Clr.primaryContainer.withOpacity(0.55),
          ])
              : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_Clr.primary, _Clr.primaryContainer],
          ),
        ),
        child: _loading
            ? const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                color: Colors.white, strokeWidth: 2.5),
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Log In",
                style: _headline(18,
                    w: FontWeight.w700, c: _Clr.onPrimary)),
            const SizedBox(width: 12),
            Icon(Icons.arrow_forward_rounded,
                color: _Clr.onPrimary, size: 22),
          ],
        ),
      ),
    ),
  );

  // ─────────────────────────────────────────────
  //  DIVIDER
  // ─────────────────────────────────────────────
  Widget _divider() => Row(children: [
    Expanded(child: _gradientLine(true)),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text("or continue with",
          style: _body(12, c: _Clr.outline.withOpacity(0.6))),
    ),
    Expanded(child: _gradientLine(false)),
  ]);

  Widget _gradientLine(bool ltr) => Container(
    height: 1.5,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(1),
      gradient: LinearGradient(
        colors: ltr
            ? [
          _Clr.outlineVariant.withOpacity(0.0),
          _Clr.outlineVariant.withOpacity(0.45),
        ]
            : [
          _Clr.outlineVariant.withOpacity(0.45),
          _Clr.outlineVariant.withOpacity(0.0),
        ],
      ),
    ),
  );

  // ─────────────────────────────────────────────
  //  SOCIAL BUTTONS  (neumorphic elevated)
  // ─────────────────────────────────────────────
  Widget _socialRow() => Row(children: [
    Expanded(
        child: _socialBtn(
            icon: Icons.g_mobiledata_rounded,
            label: "Google",
            onTap: () {})),
    const SizedBox(width: 16),
    Expanded(
        child: _socialBtn(
            icon: Icons.phone_android_rounded,
            label: "Phone",
            onTap: () {})),
  ]);

  Widget _socialBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: _neumorphicElevated(),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: _Clr.onSurfaceVariant, size: 24),
            const SizedBox(width: 8),
            Text(label,
                style: _body(14, w: FontWeight.w600, c: _Clr.onSurface)),
          ]),
        ),
      );

  // ─────────────────────────────────────────────
  //  INFO CARDS  (glass / bento style)
  // ─────────────────────────────────────────────
  Widget _infoCards() => Row(children: [
    Expanded(child: _glassCard(Icons.verified_user_outlined, "Secure Data",
        "End‑to‑end encrypted profile storage.")),
    const SizedBox(width: 16),
    Expanded(child: _glassCard(Icons.favorite_outlined, "Track Impact",
        "See how your donations help others.")),
  ]);

  Widget _glassCard(IconData icon, String title, String sub) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _Clr.surfaceContainerHighest.withOpacity(0.4),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
          color: _Clr.outlineVariant.withOpacity(0.15), width: 1.5),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 32,
        height: 32,
        decoration: _claymorphicSecondary(r: 8),
        child: Icon(icon, color: _Clr.onSecondaryContainer, size: 18),
      ),
      const SizedBox(height: 10),
      Text(title, style: _headline(12, w: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(sub, style: _body(10, c: _Clr.onSurfaceVariant)),
    ]),
  );

  // ─────────────────────────────────────────────
  //  SIGN UP LINK
  // ─────────────────────────────────────────────
  Widget _signUpLink() => Center(
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text("Don't have an account? ",
          style: _body(14, c: _Clr.onSurfaceVariant)),
      GestureDetector(
        onTap: () =>
            Navigator.pushNamed(context, DonorSignUpScreen.routeName),
        child:
        Text("Sign Up", style: _headline(14, w: FontWeight.w700, c: _Clr.primary)),
      ),
    ]),
  );
}