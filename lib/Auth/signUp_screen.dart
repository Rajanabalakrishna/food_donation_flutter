import 'package:flutter/material.dart';
import 'package:food_donate/Auth/services/auth_services.dart';

import '../apptheme.dart';
import 'login_Screen.dart';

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
  int _currentStep = 0;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // Password strength
  double _passwordStrength = 0;
  String _passwordStrengthLabel = "";
  Color _passwordStrengthColor = AppTheme.borderColor;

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
    Color color = AppTheme.borderColor;

    if (password.isEmpty) {
      strength = 0;
      label = "";
      color = AppTheme.borderColor;
    } else if (password.length < 6) {
      strength = 0.25;
      label = "Weak";
      color = AppTheme.errorColor;
    } else if (password.length < 8) {
      strength = 0.5;
      label = "Fair";
      color = AppTheme.warningColor;
    } else if (RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(password)) {
      if (RegExp(r'^(?=.*[!@#\$%\^&\*])').hasMatch(password)) {
        strength = 1.0;
        label = "Strong";
        color = AppTheme.successColor;
      } else {
        strength = 0.75;
        label = "Good";
        color = AppTheme.accentColor;
      }
    } else {
      strength = 0.5;
      label = "Fair";
      color = AppTheme.warningColor;
    }

    setState(() {
      _passwordStrength = strength;
      _passwordStrengthLabel = label;
      _passwordStrengthColor = color;
    });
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
        AppTheme.showSnackBar(
          context,
          "Please agree to the Terms of Service",
          isError: true,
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
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    AppTheme.spacingXl,
                    AppTheme.spacingXxl,
                    AppTheme.spacingXl,
                    bottomInset > 0
                        ? bottomInset + 20
                        : AppTheme.spacing3xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoCard(),
                      const SizedBox(height: 24),
                      _buildStepIndicator(),
                      const SizedBox(height: 28),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Personal Info Section ──
                            _buildSectionHeader(
                              "Personal Information",
                              Icons.person_outline_rounded,
                              stepIndex: 0,
                            ),
                            const SizedBox(height: 16),
                            _buildLabel("Full Name"),
                            const SizedBox(height: 8),
                            _buildField(
                              controller: _nameController,
                              hint: "e.g., Jane Doe",
                              icon: Icons.person_outline_rounded,
                              action: TextInputAction.next,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? "Full Name is required"
                                  : null,
                            ),
                            const SizedBox(height: 18),
                            _buildLabel("Email Address"),
                            const SizedBox(height: 8),
                            _buildField(
                              controller: _emailController,
                              hint: "e.g., jane@example.com",
                              icon: Icons.alternate_email_rounded,
                              keyboard: TextInputType.emailAddress,
                              action: TextInputAction.next,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return "Email is required";
                                }
                                if (!RegExp(
                                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                    .hasMatch(v.trim())) {
                                  return "Please enter a valid email";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            _buildLabel("Contact Number"),
                            const SizedBox(height: 8),
                            _buildField(
                              controller: _contactController,
                              hint: "e.g., +1234567890",
                              icon: Icons.phone_outlined,
                              keyboard: TextInputType.phone,
                              action: TextInputAction.next,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? "Contact number is required"
                                  : null,
                            ),

                            const SizedBox(height: 28),

                            // ── Additional Info Section ──
                            _buildSectionHeader(
                              "Additional Details",
                              Icons.info_outline_rounded,
                              stepIndex: 1,
                            ),
                            const SizedBox(height: 16),
                            _buildLabel("Occupation"),
                            const SizedBox(height: 8),
                            _buildField(
                              controller: _occupationController,
                              hint: "e.g., Restaurant Owner",
                              icon: Icons.work_outline_rounded,
                              action: TextInputAction.next,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? "Occupation is required"
                                  : null,
                            ),
                            const SizedBox(height: 18),
                            _buildLabel("Permanent Address"),
                            const SizedBox(height: 8),
                            _buildField(
                              controller: _addressController,
                              hint: "Enter street address",
                              icon: Icons.location_on_outlined,
                              action: TextInputAction.next,
                              validator: (v) => v == null || v.trim().isEmpty
                                  ? "Address is required"
                                  : null,
                            ),

                            const SizedBox(height: 28),

                            // ── Security Section ──
                            _buildSectionHeader(
                              "Security",
                              Icons.shield_outlined,
                              stepIndex: 2,
                            ),
                            const SizedBox(height: 16),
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
                            const SizedBox(height: 18),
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

                      const SizedBox(height: 24),

                      // ── Terms Checkbox ──
                      _buildTermsCheckbox(),

                      const SizedBox(height: 24),

                      // ── Submit Button ──
                      _buildSubmitButton(),

                      const SizedBox(height: 16),


                      const SizedBox(height: 16),

                      // ── NGO Registration ──
                      _buildNgoButton(),

                      const SizedBox(height: 28),

                      // ── Login Link ──
                      _buildLoginLink(),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  HEADER
  // ─────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryColor,
            Color(0xFF2A4F7A),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.warningColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.warningColor.withOpacity(0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: AppTheme.warningColor,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          "Join Community",
                          style: TextStyle(
                            color: AppTheme.warningColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Create Account",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Start saving food & feeding your community",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  INFO CARD
  // ─────────────────────────────────────────────
  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: AppTheme.borderColor.withOpacity(0.5),
        ),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: AppTheme.successColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Donor Registration",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  "Every donation counts — join the mission!",
                  style: TextStyle(
                    color: AppTheme.textSecondary.withOpacity(0.8),
                    fontSize: 12,
                    height: 1.3,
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
  //  STEP INDICATOR
  // ─────────────────────────────────────────────
  Widget _buildStepIndicator() {
    final steps = ["Personal", "Details", "Security"];
    return Row(
      children: List.generate(steps.length, (index) {
        bool isActive = index <= _currentStep;
        bool isLast = index == steps.length - 1;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppTheme.accentColor
                                : AppTheme.borderColor.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: isActive && index < _currentStep
                                ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 16,
                            )
                                : Text(
                              "${index + 1}",
                              style: TextStyle(
                                color: isActive
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: index < _currentStep
                                  ? AppTheme.accentColor
                                  : AppTheme.borderColor.withOpacity(0.5),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        steps[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                          isActive ? FontWeight.w600 : FontWeight.w400,
                          color: isActive
                              ? AppTheme.accentColor
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // ─────────────────────────────────────────────
  //  SECTION HEADER
  // ─────────────────────────────────────────────
  Widget _buildSectionHeader(
      String title,
      IconData icon, {
        required int stepIndex,
      }) {
    return GestureDetector(
      onTap: () => setState(() => _currentStep = stepIndex),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.accentColor.withOpacity(0.06),
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(
            color: AppTheme.accentColor.withOpacity(0.15),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.accentColor, size: 20),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  LABEL
  // ─────────────────────────────────────────────
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(text, style: AppTheme.labelMd),
    );
  }

  // ─────────────────────────────────────────────
  //  TEXT FIELD
  // ─────────────────────────────────────────────
  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    TextInputAction action = TextInputAction.done,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      textInputAction: action,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppTheme.textPrimary,
      ),
      decoration: AppTheme.inputDecoration(
        hintText: hint,
        prefixIcon: icon,
      ),
      validator: validator,
      onChanged: (_) => _updateStep(),
    );
  }

  // ─────────────────────────────────────────────
  //  PASSWORD FIELD
  // ─────────────────────────────────────────────
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool isVisible,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !isVisible,
      textInputAction: TextInputAction.next,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppTheme.textPrimary,
      ),
      decoration: AppTheme.inputDecoration(
        hintText: hint,
        prefixIcon: Icons.lock_outline_rounded,
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 4),
          child: IconButton(
            icon: Icon(
              isVisible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppTheme.textSecondary.withOpacity(0.5),
              size: 20,
            ),
            onPressed: onToggle,
          ),
        ),
      ),
      validator: validator,
      onChanged: (_) => _updateStep(),
    );
  }

  // ─────────────────────────────────────────────
  //  PASSWORD STRENGTH INDICATOR
  // ─────────────────────────────────────────────
  Widget _buildStrengthIndicator() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 4, right: 4),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _passwordStrength,
                    backgroundColor: AppTheme.borderColor,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _passwordStrengthColor,
                    ),
                    minHeight: 4,
                  ),
                ),
              ),
              if (_passwordStrengthLabel.isNotEmpty) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _passwordStrengthColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _passwordStrengthLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _passwordStrengthColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  TERMS CHECKBOX
  // ─────────────────────────────────────────────
  Widget _buildTermsCheckbox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _agreeToTerms
            ? AppTheme.successColor.withOpacity(0.04)
            : AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: _agreeToTerms
              ? AppTheme.successColor.withOpacity(0.3)
              : AppTheme.borderColor,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Checkbox(
              value: _agreeToTerms,
              activeColor: AppTheme.successColor,
              side: BorderSide(
                color: AppTheme.borderColor,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged: (val) {
                setState(() => _agreeToTerms = val ?? false);
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
                children: [
                  const TextSpan(text: "I agree to the "),
                  TextSpan(
                    text: "Terms of Service",
                    style: TextStyle(
                      color: AppTheme.accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(text: " and "),
                  TextSpan(
                    text: "Privacy Policy",
                    style: TextStyle(
                      color: AppTheme.accentColor,
                      fontWeight: FontWeight.w600,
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
  //  SUBMIT BUTTON
  // ─────────────────────────────────────────────
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppTheme.primaryColor.withOpacity(0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.volunteer_activism_rounded, size: 20),
            SizedBox(width: 10),
            Text(
              "Become a Donor",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  GOOGLE BUTTON
  // ─────────────────────────────────────────────
  Widget _buildGoogleButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: () => authService.signInWithGoogleBrowser(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.textPrimary,
          side: const BorderSide(color: AppTheme.borderColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Text(
                  "G",
                  style: TextStyle(
                    color: AppTheme.errorColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              "Sign up with Google",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  NGO BUTTON
  // ─────────────────────────────────────────────
  Widget _buildNgoButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: () => Navigator.pushNamed(context, '/ngo-signup'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.purpleColor,
          side: BorderSide(
            color: AppTheme.purpleColor.withOpacity(0.4),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          backgroundColor: AppTheme.purpleColor.withOpacity(0.04),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.purpleColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.groups_rounded,
                color: AppTheme.purpleColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              "Register as NGO",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppTheme.purpleColor,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.arrow_forward_rounded,
              color: AppTheme.purpleColor.withOpacity(0.7),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  LOGIN LINK
  // ─────────────────────────────────────────────
  Widget _buildLoginLink() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Already have an account? ",
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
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
                color: AppTheme.accentColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  UPDATE STEP TRACKER
  // ─────────────────────────────────────────────
  void _updateStep() {
    int step = 0;

    bool personalDone = _nameController.text.trim().isNotEmpty &&
        _emailController.text.trim().isNotEmpty &&
        _contactController.text.trim().isNotEmpty;

    bool detailsDone = _occupationController.text.trim().isNotEmpty &&
        _addressController.text.trim().isNotEmpty;

    if (personalDone) step = 1;
    if (personalDone && detailsDone) step = 2;

    if (step != _currentStep) {
      setState(() => _currentStep = step);
    }
  }
}