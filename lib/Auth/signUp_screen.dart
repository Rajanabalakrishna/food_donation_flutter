import 'package:flutter/material.dart';
import 'package:food_donate/Auth/services/auth_services.dart';
import 'login_Screen.dart';

// ─────────────────────────────────────────────
// DESIGN SYSTEM (Matching HTML Theme)
// ─────────────────────────────────────────────
class AppDesign {
  static const Color primary = Color(0xFF005DA7);
  static const Color primaryContainer = Color(0xFF2976C7);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFF006B58);
  static const Color secondaryContainer = Color(0xFF67F7D5);
  static const Color onSecondaryContainer = Color(0xFF00705C);
  static const Color tertiary = Color(0xFF864A53);
  static const Color tertiaryContainer = Color(0xFFA3626B);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);
  static const Color surface = Color(0xFFF6FAFE);
  static const Color background = Color(0xFFF6FAFE);
  static const Color onSurface = Color(0xFF171C1F);
  static const Color onSurfaceVariant = Color(0xFF414751);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF0F4F8);
  static const Color surfaceContainer = Color(0xFFEAEEF2);
  static const Color surfaceContainerHigh = Color(0xFFE4E9ED);
  static const Color surfaceContainerHighest = Color(0xFFDFE3E7);
  static const Color surfaceDim = Color(0xFFD6DADE);
  static const Color outline = Color(0xFF717783);
  static const Color outlineVariant = Color(0xFFC1C7D3);
  static const Color primaryFixed = Color(0xFFD4E3FF);
  static const Color primaryFixedDim = Color(0xFFA4C9FF);
  static const Color secondaryFixed = Color(0xFF6BFAD8);
  static const Color secondaryFixedDim = Color(0xFF48DDBC);
  static const Color tertiaryFixed = Color(0xFFFFD9DD);
  static const Color inverseSurface = Color(0xFF2C3134);
  static const Color inversePrimary = Color(0xFFA4C9FF);
  static const Color inverseOnSurface = Color(0xFFEDF1F5);

  static const Color successColor = Color(0xFF006B58);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color accentColor = Color(0xFF005DA7);
  static const Color purpleColor = Color(0xFF864A53);

  static const String headlineFont = 'PlusJakartaSans';
  static const String bodyFont = 'Inter';
}

class DonorSignUpScreen extends StatefulWidget {
  static const String routeName = '/auth-screen';
  const DonorSignUpScreen({super.key});

  @override
  State<DonorSignUpScreen> createState() => _DonorSignUpScreenState();
}

class _DonorSignUpScreenState extends State<DonorSignUpScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final AuthService authService = AuthService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
  TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _agreeToTerms = false;
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // Password strength
  double _passwordStrength = 0;
  String _passwordStrengthLabel = "";
  Color _passwordStrengthColor = AppDesign.outlineVariant;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();

    _passwordController.addListener(_checkPasswordStrength);
  }

  void _checkPasswordStrength() {
    String password = _passwordController.text;
    double strength = 0;
    String label = "";
    Color color = AppDesign.outlineVariant;

    if (password.isEmpty) {
      strength = 0;
      label = "";
      color = AppDesign.outlineVariant;
    } else if (password.length < 6) {
      strength = 0.25;
      label = "Weak";
      color = AppDesign.error;
    } else if (password.length < 8) {
      strength = 0.5;
      label = "Fair";
      color = AppDesign.warningColor;
    } else if (RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)')
        .hasMatch(password)) {
      if (RegExp(r'^(?=.*[!@#\$%\^&\*])').hasMatch(password)) {
        strength = 1.0;
        label = "Strong";
        color = AppDesign.successColor;
      } else {
        strength = 0.75;
        label = "Good";
        color = AppDesign.accentColor;
      }
    } else {
      strength = 0.5;
      label = "Fair";
      color = AppDesign.warningColor;
    }

    if (strength != _passwordStrength || label != _passwordStrengthLabel) {
      setState(() {
        _passwordStrength = strength;
        _passwordStrengthLabel = label;
        _passwordStrengthColor = color;
      });
    }
  }

  void signUpUser() {
    authService.signUpUser(
      context: context,
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
      district: _addressController.text.trim(),
      contact: _contactController.text.trim(),
      occupation: _occupationController.text.trim(),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (!_agreeToTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Please agree to the Terms of Service"),
            backgroundColor: AppDesign.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
        return;
      }
      setState(() => _isLoading = true);
      signUpUser();
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _isLoading = false);
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _occupationController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _contactController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppDesign.background,
      body: Stack(
        children: [
          // ── Background Blobs (repaintBoundary to isolate) ──
          Positioned(
            top: -60,
            right: -80,
            child: RepaintBoundary(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppDesign.primaryFixedDim.withOpacity(0.35),
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.4,
            left: -70,
            child: RepaintBoundary(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppDesign.secondaryFixed.withOpacity(0.25),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -40,
            child: RepaintBoundary(
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppDesign.tertiaryFixed.withOpacity(0.2),
                ),
              ),
            ),
          ),

          // ── Main Content ──
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          24,
                          8,
                          24,
                          bottomInset > 0 ? bottomInset + 20 : 40,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 24),
                            _buildHeroHeader(),
                            const SizedBox(height: 32),
                            _buildMainCard(),
                            const SizedBox(height: 24),
                            _buildNgoButton(),
                            const SizedBox(height: 32),
                            _buildLoginLink(),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // TOP BAR
  // ─────────────────────────────────────────────
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppDesign.surfaceContainerLowest,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppDesign.primary.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppDesign.onSurfaceVariant,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppDesign.primary,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppDesign.primary.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.restaurant_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            "FoodShare",
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: AppDesign.primary,
            ),
          ),
          const Spacer(),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppDesign.secondaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppDesign.secondaryContainer.withOpacity(0.5),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_rounded,
                  color: AppDesign.onSecondaryContainer,
                  size: 14,
                ),
                SizedBox(width: 4),
                Text(
                  "Join",
                  style: TextStyle(
                    color: AppDesign.onSecondaryContainer,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // HERO HEADER
  // ─────────────────────────────────────────────
  Widget _buildHeroHeader() {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: "Create\n",
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: AppDesign.onSurface,
                    height: 1.1,
                    letterSpacing: -1.5,
                  ),
                ),
                TextSpan(
                  text: "Account",
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: AppDesign.primary,
                    height: 1.1,
                    letterSpacing: -1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "Start saving food & feeding\nyour community today.",
            style: TextStyle(
              fontFamily: 'Inter',
              color: AppDesign.onSurfaceVariant,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // MAIN CARD
  // ─────────────────────────────────────────────
  Widget _buildMainCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppDesign.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppDesign.primary.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(),
          const SizedBox(height: 28),

          // ── Form ──
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Personal Info Section ──
                _buildSectionHeader(
                  "Personal Information",
                  Icons.person_outline_rounded,
                ),
                const SizedBox(height: 20),

                _buildLabel("Full Name"),
                const SizedBox(height: 8),
                _buildInputField(
                  controller: _nameController,
                  hint: "e.g., Jane Doe",
                  icon: Icons.person_outline_rounded,
                  action: TextInputAction.next,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? "Full Name is required"
                      : null,
                ),

                const SizedBox(height: 20),
                _buildLabel("Email Address"),
                const SizedBox(height: 8),
                _buildInputField(
                  controller: _emailController,
                  hint: "name@example.com",
                  icon: Icons.alternate_email_rounded,
                  keyboard: TextInputType.emailAddress,
                  action: TextInputAction.next,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return "Email is required";
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                        .hasMatch(v.trim())) {
                      return "Please enter a valid email";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),
                _buildLabel("Contact Number"),
                const SizedBox(height: 8),
                _buildInputField(
                  controller: _contactController,
                  hint: "e.g., +1234567890",
                  icon: Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                  action: TextInputAction.next,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? "Contact number is required"
                      : null,
                ),

                const SizedBox(height: 32),

                // ── Additional Info Section ──
                _buildSectionHeader(
                  "Additional Details",
                  Icons.info_outline_rounded,
                ),
                const SizedBox(height: 20),

                _buildLabel("Occupation"),
                const SizedBox(height: 8),
                _buildInputField(
                  controller: _occupationController,
                  hint: "e.g., Restaurant Owner",
                  icon: Icons.work_outline_rounded,
                  action: TextInputAction.next,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? "Occupation is required"
                      : null,
                ),

                const SizedBox(height: 20),
                _buildLabel("Permanent Address"),
                const SizedBox(height: 8),
                _buildInputField(
                  controller: _addressController,
                  hint: "Enter street address",
                  icon: Icons.location_on_outlined,
                  action: TextInputAction.next,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? "Address is required"
                      : null,
                ),

                const SizedBox(height: 32),

                // ── Security Section ──
                _buildSectionHeader(
                  "Security",
                  Icons.shield_outlined,
                ),
                const SizedBox(height: 20),

                _buildLabel("Create Password"),
                const SizedBox(height: 8),
                _buildPasswordField(
                  controller: _passwordController,
                  hint: "Min. 6 characters",
                  isVisible: _isPasswordVisible,
                  onToggle: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return "Password is required";
                    }
                    if (v.length < 6) {
                      return "Must be at least 6 characters";
                    }
                    return null;
                  },
                ),
                if (_passwordController.text.isNotEmpty)
                  _buildStrengthIndicator(),

                const SizedBox(height: 20),
                _buildLabel("Confirm Password"),
                const SizedBox(height: 8),
                _buildPasswordField(
                  controller: _confirmPasswordController,
                  hint: "Re-enter password",
                  isVisible: _isConfirmPasswordVisible,
                  onToggle: () {
                    setState(() {
                      _isConfirmPasswordVisible =
                      !_isConfirmPasswordVisible;
                    });
                  },
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return "Please confirm your password";
                    }
                    if (v != _passwordController.text) {
                      return "Passwords do not match";
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
          _buildTermsCheckbox(),
          const SizedBox(height: 28),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // CARD HEADER — FIX: Wrapped text column in Expanded
  // ─────────────────────────────────────────────
  Widget _buildCardHeader() {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppDesign.secondaryContainer.withOpacity(0.4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.volunteer_activism_rounded,
            color: AppDesign.onSecondaryContainer,
            size: 26,
          ),
        ),
        const SizedBox(width: 14),
        // ✅ FIX: Expanded prevents overflow
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Donor Registration",
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.w700,
                  fontSize: 20,
                  color: AppDesign.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                "Every donation counts — join the mission!",
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: AppDesign.onSurfaceVariant,
                  fontSize: 13,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // SECTION HEADER — Simplified (no step tracking)
  // ─────────────────────────────────────────────
  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppDesign.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppDesign.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppDesign.primary.withOpacity(0.15),
                  AppDesign.primaryContainer.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppDesign.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppDesign.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // LABEL
  // ─────────────────────────────────────────────
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppDesign.onSurfaceVariant,
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // INPUT FIELD — Optimized (lighter shadows)
  // ─────────────────────────────────────────────
  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    TextInputAction action = TextInputAction.done,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppDesign.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppDesign.outlineVariant.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        textInputAction: action,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppDesign.onSurface,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'Inter',
            color: AppDesign.outlineVariant,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 16, right: 12),
            child: Icon(icon, color: AppDesign.outline, size: 22),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 50),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppDesign.primary.withOpacity(0.4),
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppDesign.error.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: AppDesign.error,
              width: 2,
            ),
          ),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          errorStyle: const TextStyle(
            fontSize: 11,
            color: AppDesign.error,
          ),
        ),
        validator: validator,
      ),
    );
  }

  // ─────────────────────────────────────────────
  // PASSWORD FIELD — Optimized (lighter shadows)
  // ─────────────────────────────────────────────
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool isVisible,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppDesign.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppDesign.outlineVariant.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: !isVisible,
        textInputAction: TextInputAction.next,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppDesign.onSurface,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'Inter',
            color: AppDesign.outlineVariant,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 16, right: 12),
            child: Icon(Icons.lock_outline_rounded,
                color: AppDesign.outline, size: 22),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 50),
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Icon(
                isVisible
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppDesign.outlineVariant,
                size: 22,
              ),
              onPressed: onToggle,
            ),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppDesign.primary.withOpacity(0.4),
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: AppDesign.error.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: AppDesign.error,
              width: 2,
            ),
          ),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          errorStyle: const TextStyle(
            fontSize: 11,
            color: AppDesign.error,
          ),
        ),
        validator: validator,
      ),
    );
  }

  // ─────────────────────────────────────────────
  // PASSWORD STRENGTH INDICATOR
  // ─────────────────────────────────────────────
  Widget _buildStrengthIndicator() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 8, right: 8),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: _passwordStrength,
                backgroundColor: AppDesign.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _passwordStrengthColor,
                ),
                minHeight: 5,
              ),
            ),
          ),
          if (_passwordStrengthLabel.isNotEmpty) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: _passwordStrengthColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _passwordStrengthLabel,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _passwordStrengthColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // TERMS CHECKBOX
  // ─────────────────────────────────────────────
  Widget _buildTermsCheckbox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _agreeToTerms
            ? AppDesign.secondaryContainer.withOpacity(0.08)
            : AppDesign.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _agreeToTerms
              ? AppDesign.secondary.withOpacity(0.3)
              : AppDesign.outlineVariant.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: _agreeToTerms,
              activeColor: AppDesign.secondary,
              side: const BorderSide(
                color: AppDesign.outlineVariant,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              onChanged: (val) {
                setState(() => _agreeToTerms = val ?? false);
              },
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: AppDesign.onSurfaceVariant,
                  fontSize: 13,
                  height: 1.5,
                ),
                children: [
                  const TextSpan(text: "I agree to the "),
                  TextSpan(
                    text: "Terms of Service",
                    style: TextStyle(
                      color: AppDesign.primary,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationColor:
                      AppDesign.primary.withOpacity(0.3),
                    ),
                  ),
                  const TextSpan(text: " and "),
                  TextSpan(
                    text: "Privacy Policy",
                    style: TextStyle(
                      color: AppDesign.primary,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                      decorationColor:
                      AppDesign.primary.withOpacity(0.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  // SUBMIT BUTTON
  // ─────────────────────────────────────────────
  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _submitForm,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _isLoading
                ? [
              AppDesign.primary.withOpacity(0.6),
              AppDesign.primaryContainer.withOpacity(0.6),
            ]
                : [
              AppDesign.primary,
              AppDesign.primaryContainer,
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppDesign.primary.withOpacity(0.25),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            ),
          )
              : const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Become a Donor",
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(width: 10),
              Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // NGO BUTTON
  // ─────────────────────────────────────────────
  Widget _buildNgoButton() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/ngo-signup'),
      child: Container(
        width: double.infinity,
        height: 58,
        decoration: BoxDecoration(
          color: AppDesign.surfaceContainerHighest.withOpacity(0.4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppDesign.outlineVariant.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppDesign.tertiaryFixed.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.groups_rounded,
                color: AppDesign.tertiary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              "Register as NGO",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppDesign.tertiary,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_rounded,
              color: AppDesign.tertiary.withOpacity(0.6),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // LOGIN LINK
  // ─────────────────────────────────────────────
  Widget _buildLoginLink() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Already have an account? ",
            style: TextStyle(
              fontFamily: 'Inter',
              color: AppDesign.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(
                context,
                DonorLoginScreen.routeName,
              );
            },
            child: const Text(
              "Log In",
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppDesign.primary,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                decoration: TextDecoration.underline,
                decorationColor: Color(0x4D005DA7),
                decorationThickness: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}