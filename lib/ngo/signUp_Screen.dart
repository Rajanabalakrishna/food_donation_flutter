import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../apptheme.dart';
import 'ngoAuthService.dart';


class NgoSignUpScreen extends StatefulWidget {
  static const String routeName = '/ngo-signup';
  const NgoSignUpScreen({super.key});

  @override
  State<NgoSignUpScreen> createState() => _NgoSignUpScreenState();
}

class _NgoSignUpScreenState extends State<NgoSignUpScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final NgoAuthService _ngoAuthService = NgoAuthService();
  int _currentStep = 0;
  bool _isLoading = false;
  bool _isSubmitting = false;

  // ─── Controllers ───
  final _ngoNameCtrl = TextEditingController();
  final _regNumberCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _altPhoneCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();

  // Location
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  double _latitude = 0.0;
  double _longitude = 0.0;
  bool _locationFetched = false;

  // Ashram
  bool _hasAshram = false;
  final _ashramNameCtrl = TextEditingController();
  final _ashramAddressCtrl = TextEditingController();
  final _ashramCapacityCtrl = TextEditingController();
  final _ashramFacilitiesCtrl = TextEditingController();

  // Members
  final _totalMembersCtrl = TextEditingController();
  final _totalVolunteersCtrl = TextEditingController();

  // Dropdowns
  String _selectedType = 'ngo';
  String _selectedCategory = 'other';

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _agreeToTerms = false;

  // Password strength
  double _passwordStrength = 0;
  String _passwordStrengthLabel = "";
  Color _passwordStrengthColor = AppTheme.borderColor;

  final List<String> _typeOptions = [
    'ngo',
    'trust',
    'ashram',
    'foundation',
    'society',
    'other',
  ];
  final List<String> _categoryOptions = [
    'education',
    'healthcare',
    'environment',
    'women_empowerment',
    'child_welfare',
    'animal_welfare',
    'disaster_relief',
    'other',
  ];

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    ));
    _animController.forward();
    _passwordCtrl.addListener(_checkPasswordStrength);
  }

  void _checkPasswordStrength() {
    String password = _passwordCtrl.text;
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
    } else if (RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)')
        .hasMatch(password)) {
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

  @override
  void dispose() {
    _ngoNameCtrl.dispose();
    _regNumberCtrl.dispose();
    _descriptionCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _phoneCtrl.dispose();
    _altPhoneCtrl.dispose();
    _websiteCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _ashramNameCtrl.dispose();
    _ashramAddressCtrl.dispose();
    _ashramCapacityCtrl.dispose();
    _ashramFacilitiesCtrl.dispose();
    _totalMembersCtrl.dispose();
    _totalVolunteersCtrl.dispose();
    _animController.dispose();
    super.dispose();
  }

  // ─── GPS LOCATION ───
  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);

    bool serviceEnabled =
    await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      AppTheme.showSnackBar(
        context,
        "Location services are disabled. Please enable them.",
        isError: true,
      );
      setState(() => _isLoading = false);
      return;
    }

    LocationPermission permission =
    await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        AppTheme.showSnackBar(
          context,
          "Location permission denied.",
          isError: true,
        );
        setState(() => _isLoading = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      AppTheme.showSnackBar(
        context,
        "Location permission permanently denied. Enable in settings.",
        isError: true,
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationFetched = true;
        _isLoading = false;
      });
      if (mounted) {
        AppTheme.showSnackBar(
          context,
          "Location captured successfully!",
        );
      }
    } catch (e) {
      AppTheme.showSnackBar(
        context,
        "Error getting location: $e",
        isError: true,
      );
      setState(() => _isLoading = false);
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeToTerms) {
      AppTheme.showSnackBar(
        context,
        "Please agree to the Terms of Service",
        isError: true,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    _ngoAuthService.signUpNgo(
      context: context,
      ngoName: _ngoNameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      phoneNumber: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      pincode: _pincodeCtrl.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      type: _selectedType,
      category: _selectedCategory,
      registrationNumber: _regNumberCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      totalMembers: int.tryParse(_totalMembersCtrl.text) ?? 0,
      totalVolunteers:
      int.tryParse(_totalVolunteersCtrl.text) ?? 0,
      hasAshram: _hasAshram,
      ashramName: _ashramNameCtrl.text.trim(),
      ashramAddress: _ashramAddressCtrl.text.trim(),
      ashramCapacity:
      int.tryParse(_ashramCapacityCtrl.text) ?? 0,
      ashramFacilities: _ashramFacilitiesCtrl.text.isNotEmpty
          ? _ashramFacilitiesCtrl.text
          .split(',')
          .map((e) => e.trim())
          .toList()
          : [],
      alternatePhone: _altPhoneCtrl.text.trim(),
      website: _websiteCtrl.text.trim(),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _isSubmitting = false);
    });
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        // ── Info Card ──
                        _buildInfoCard(),
                        const SizedBox(height: 24),

                        // ── Step Indicator ──
                        _buildStepIndicator(),
                        const SizedBox(height: 28),

                        // ── Step Content ──
                        _buildStepContent(),

                        const SizedBox(height: 28),

                        // ── Navigation Buttons ──
                        _buildNavigationButtons(),

                        // ── Terms (only step 3) ──
                        if (_currentStep == 3) ...[
                          const SizedBox(height: 20),
                          _buildTermsCheckbox(),
                        ],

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
          ),
        ],
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  HEADER
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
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
                      backgroundColor:
                      Colors.white.withOpacity(0.12),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(10),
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
                      color: AppTheme.purpleColor
                          .withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.purpleColor
                            .withOpacity(0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          color: AppTheme.purpleColor,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "NGO Registration",
                          style: TextStyle(
                            color: AppTheme.purpleColor,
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
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Register Your NGO",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Start making an impact in your community",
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

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  INFO CARD
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildInfoCard() {
    final stepInfo = [
      {
        'icon': Icons.business_rounded,
        'title': 'Organization Details',
        'sub': 'Tell us about your NGO',
        'color': AppTheme.accentColor,
      },
      {
        'icon': Icons.location_on_rounded,
        'title': 'Location & Address',
        'sub': 'Where is your NGO located?',
        'color': AppTheme.successColor,
      },
      {
        'icon': Icons.groups_rounded,
        'title': 'Ashram & Team',
        'sub': 'Ashram details and team size',
        'color': AppTheme.warningColor,
      },
      {
        'icon': Icons.shield_outlined,
        'title': 'Contact & Security',
        'sub': 'Contact info and password',
        'color': AppTheme.purpleColor,
      },
    ];

    final info = stepInfo[_currentStep];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius:
        BorderRadius.circular(AppTheme.radiusLg),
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
              color: (info['color'] as Color)
                  .withOpacity(0.1),
              borderRadius:
              BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Icon(
              info['icon'] as IconData,
              color: info['color'] as Color,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  info['title'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  info['sub'] as String,
                  style: TextStyle(
                    color: AppTheme.textSecondary
                        .withOpacity(0.8),
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "Step ${_currentStep + 1}/4",
              style: const TextStyle(
                color: AppTheme.accentColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  STEP INDICATOR
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildStepIndicator() {
    final steps = ["Basic", "Location", "Ashram", "Contact"];
    return Row(
      children: List.generate(steps.length, (index) {
        bool isActive = index <= _currentStep;
        bool isDone = index < _currentStep;
        bool isLast = index == steps.length - 1;
        return Expanded(
          child: GestureDetector(
            onTap: () =>
                setState(() => _currentStep = index),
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
                            : AppTheme.borderColor
                            .withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: isDone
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
                                : AppTheme
                                .textSecondary,
                            fontSize: 12,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: isDone
                              ? AppTheme.accentColor
                              : AppTheme.borderColor
                              .withOpacity(0.5),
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
                      fontSize: 10,
                      fontWeight: isActive
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isActive
                          ? AppTheme.accentColor
                          : AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  STEP CONTENT SWITCHER
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildBasicInfoStep();
      case 1:
        return _buildLocationStep();
      case 2:
        return _buildAshramMembersStep();
      case 3:
        return _buildContactStep();
      default:
        return const SizedBox.shrink();
    }
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  STEP 1: BASIC INFO
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildBasicInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          "Organization Info",
          Icons.business_rounded,
        ),
        const SizedBox(height: 16),
        _buildLabel("NGO Name *"),
        const SizedBox(height: 8),
        _buildField(
          controller: _ngoNameCtrl,
          hint: "e.g., Hope Foundation",
          icon: Icons.business_rounded,
          validator: (v) =>
          v == null || v.isEmpty
              ? "NGO name is required"
              : null,
        ),
        const SizedBox(height: 18),
        _buildLabel("Organization Type *"),
        const SizedBox(height: 8),
        _buildDropdown(
          value: _selectedType,
          items: _typeOptions,
          icon: Icons.category_rounded,
          onChanged: (v) =>
              setState(() => _selectedType = v!),
        ),
        const SizedBox(height: 18),
        _buildLabel("Category *"),
        const SizedBox(height: 8),
        _buildDropdown(
          value: _selectedCategory,
          items: _categoryOptions,
          icon: Icons.label_rounded,
          onChanged: (v) =>
              setState(() => _selectedCategory = v!),
        ),
        const SizedBox(height: 18),
        _buildLabel("Registration Number"),
        const SizedBox(height: 8),
        _buildField(
          controller: _regNumberCtrl,
          hint: "e.g., NGO/KA/2024/001",
          icon: Icons.numbers_rounded,
        ),
        const SizedBox(height: 18),
        _buildLabel("Description"),
        const SizedBox(height: 8),
        _buildField(
          controller: _descriptionCtrl,
          hint: "Briefly describe your NGO",
          icon: Icons.description_rounded,
          maxLines: 3,
        ),
      ],
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  STEP 2: LOCATION
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildLocationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          "Location Details",
          Icons.location_on_rounded,
        ),
        const SizedBox(height: 16),

        // ── GPS Card ──
        _buildGpsCard(),

        const SizedBox(height: 20),
        _buildLabel("Address *"),
        const SizedBox(height: 8),
        _buildField(
          controller: _addressCtrl,
          hint: "Street address",
          icon: Icons.location_on_outlined,
          validator: (v) =>
          v == null || v.isEmpty
              ? "Address is required"
              : null,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  _buildLabel("City *"),
                  const SizedBox(height: 8),
                  _buildField(
                    controller: _cityCtrl,
                    hint: "e.g., Bengaluru",
                    icon: Icons.location_city_rounded,
                    validator: (v) =>
                    v == null || v.isEmpty
                        ? "Required"
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  _buildLabel("State *"),
                  const SizedBox(height: 8),
                  _buildField(
                    controller: _stateCtrl,
                    hint: "e.g., Karnataka",
                    icon: Icons.map_rounded,
                    validator: (v) =>
                    v == null || v.isEmpty
                        ? "Required"
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _buildLabel("Pincode *"),
        const SizedBox(height: 8),
        _buildField(
          controller: _pincodeCtrl,
          hint: "e.g., 560001",
          icon: Icons.pin_drop_rounded,
          keyboard: TextInputType.number,
          validator: (v) =>
          v == null || v.isEmpty
              ? "Pincode is required"
              : null,
        ),
      ],
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  GPS CARD
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildGpsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _locationFetched
            ? AppTheme.successColor.withOpacity(0.04)
            : AppTheme.accentColor.withOpacity(0.04),
        borderRadius:
        BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: _locationFetched
              ? AppTheme.successColor.withOpacity(0.3)
              : AppTheme.accentColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _locationFetched
                  ? AppTheme.successColor.withOpacity(0.1)
                  : AppTheme.accentColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _locationFetched
                  ? Icons.check_circle_rounded
                  : Icons.my_location_rounded,
              color: _locationFetched
                  ? AppTheme.successColor
                  : AppTheme.accentColor,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _locationFetched
                ? "Location Captured"
                : "Get GPS Location",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _locationFetched
                ? "Lat: ${_latitude.toStringAsFixed(6)}, Lng: ${_longitude.toStringAsFixed(6)}"
                : "Tap button to capture your current location",
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed:
              _isLoading ? null : _getCurrentLocation,
              style: ElevatedButton.styleFrom(
                backgroundColor: _locationFetched
                    ? AppTheme.successColor
                    : AppTheme.accentColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                AppTheme.accentColor.withOpacity(0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppTheme.radiusSm,
                  ),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(
                    _locationFetched
                        ? Icons.refresh_rounded
                        : Icons.gps_fixed_rounded,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _locationFetched
                        ? "Update Location"
                        : "Get GPS Location",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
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

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  STEP 3: ASHRAM & MEMBERS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildAshramMembersStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          "Team Details",
          Icons.groups_rounded,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  _buildLabel("Total Members"),
                  const SizedBox(height: 8),
                  _buildField(
                    controller: _totalMembersCtrl,
                    hint: "0",
                    icon: Icons.people_rounded,
                    keyboard: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  _buildLabel("Volunteers"),
                  const SizedBox(height: 8),
                  _buildField(
                    controller: _totalVolunteersCtrl,
                    hint: "0",
                    icon: Icons.volunteer_activism_rounded,
                    keyboard: TextInputType.number,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // ── Ashram Toggle ──
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _hasAshram
                ? AppTheme.warningColor.withOpacity(0.04)
                : AppTheme.cardColor,
            borderRadius:
            BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: _hasAshram
                  ? AppTheme.warningColor.withOpacity(0.3)
                  : AppTheme.borderColor,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.temple_hindu_rounded,
                  color: AppTheme.warningColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Has Ashram?",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      "Enable if your NGO runs an ashram",
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _hasAshram,
                activeColor: AppTheme.warningColor,
                onChanged: (v) =>
                    setState(() => _hasAshram = v),
              ),
            ],
          ),
        ),

        if (_hasAshram) ...[
          const SizedBox(height: 20),
          _buildSectionHeader(
            "Ashram Details",
            Icons.temple_buddhist_rounded,
          ),
          const SizedBox(height: 16),
          _buildLabel("Ashram Name"),
          const SizedBox(height: 8),
          _buildField(
            controller: _ashramNameCtrl,
            hint: "e.g., Shanti Ashram",
            icon: Icons.temple_buddhist_rounded,
          ),
          const SizedBox(height: 18),
          _buildLabel("Ashram Address"),
          const SizedBox(height: 8),
          _buildField(
            controller: _ashramAddressCtrl,
            hint: "Full address of ashram",
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 18),
          _buildLabel("Capacity"),
          const SizedBox(height: 8),
          _buildField(
            controller: _ashramCapacityCtrl,
            hint: "e.g., 200",
            icon: Icons.group_rounded,
            keyboard: TextInputType.number,
          ),
          const SizedBox(height: 18),
          _buildLabel("Facilities (comma separated)"),
          const SizedBox(height: 8),
          _buildField(
            controller: _ashramFacilitiesCtrl,
            hint:
            "e.g., meditation hall, kitchen, library",
            icon: Icons.list_rounded,
            maxLines: 2,
          ),
        ],
      ],
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  STEP 4: CONTACT & SECURITY
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildContactStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          "Contact Information",
          Icons.contact_phone_rounded,
        ),
        const SizedBox(height: 16),
        _buildLabel("Email *"),
        const SizedBox(height: 8),
        _buildField(
          controller: _emailCtrl,
          hint: "ngo@example.com",
          icon: Icons.alternate_email_rounded,
          keyboard: TextInputType.emailAddress,
          validator: (v) {
            if (v == null || v.isEmpty) {
              return "Email is required";
            }
            if (!RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$')
                .hasMatch(v)) {
              return "Enter a valid email";
            }
            return null;
          },
        ),
        const SizedBox(height: 18),
        _buildLabel("Phone Number *"),
        const SizedBox(height: 8),
        _buildField(
          controller: _phoneCtrl,
          hint: "+91 9876543210",
          icon: Icons.phone_rounded,
          keyboard: TextInputType.phone,
          validator: (v) =>
          v == null || v.isEmpty
              ? "Phone number is required"
              : null,
        ),
        const SizedBox(height: 18),
        _buildLabel("Alternate Phone"),
        const SizedBox(height: 8),
        _buildField(
          controller: _altPhoneCtrl,
          hint: "+91 1234567890",
          icon: Icons.phone_android_rounded,
          keyboard: TextInputType.phone,
        ),
        const SizedBox(height: 18),
        _buildLabel("Website"),
        const SizedBox(height: 8),
        _buildField(
          controller: _websiteCtrl,
          hint: "https://www.yourngo.org",
          icon: Icons.language_rounded,
        ),

        const SizedBox(height: 28),

        _buildSectionHeader(
          "Security",
          Icons.shield_outlined,
        ),
        const SizedBox(height: 16),
        _buildLabel("Password *"),
        const SizedBox(height: 8),
        _buildPasswordField(
          controller: _passwordCtrl,
          hint: "Min. 6 characters",
          isVisible: _isPasswordVisible,
          onToggle: () => setState(
                () => _isPasswordVisible =
            !_isPasswordVisible,
          ),
          validator: (v) {
            if (v == null || v.isEmpty) {
              return "Password is required";
            }
            if (v.length < 6) {
              return "Min 6 characters";
            }
            return null;
          },
        ),
        if (_passwordCtrl.text.isNotEmpty)
          _buildStrengthIndicator(),
        const SizedBox(height: 18),
        _buildLabel("Confirm Password *"),
        const SizedBox(height: 8),
        _buildPasswordField(
          controller: _confirmPasswordCtrl,
          hint: "Re-enter password",
          isVisible: _isConfirmPasswordVisible,
          onToggle: () => setState(
                () => _isConfirmPasswordVisible =
            !_isConfirmPasswordVisible,
          ),
          validator: (v) {
            if (v != _passwordCtrl.text) {
              return "Passwords do not match";
            }
            return null;
          },
        ),
      ],
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  NAVIGATION BUTTONS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildNavigationButtons() {
    return Row(
      children: [
        if (_currentStep > 0) ...[
          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: () =>
                    setState(() => _currentStep--),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textSecondary,
                  side: const BorderSide(
                    color: AppTheme.borderColor,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.radiusMd,
                    ),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.arrow_back_rounded,
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      "Back",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isSubmitting
                  ? null
                  : () {
                if (_currentStep < 3) {
                  setState(() => _currentStep++);
                  _animController.reset();
                  _animController.forward();
                } else {
                  _submitForm();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _currentStep < 3
                    ? AppTheme.accentColor
                    : AppTheme.primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                AppTheme.primaryColor.withOpacity(0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppTheme.radiusMd,
                  ),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
                  : Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  if (_currentStep == 3) ...[
                    const Icon(
                      Icons.volunteer_activism_rounded,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    _currentStep < 3
                        ? "Next"
                        : "Register NGO",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_currentStep < 3) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  TERMS CHECKBOX
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildTermsCheckbox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _agreeToTerms
            ? AppTheme.successColor.withOpacity(0.04)
            : AppTheme.cardColor,
        borderRadius:
        BorderRadius.circular(AppTheme.radiusMd),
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
              side: const BorderSide(
                color: AppTheme.borderColor,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              onChanged: (val) => setState(
                    () => _agreeToTerms = val ?? false,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: const TextSpan(
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
                children: [
                  TextSpan(text: "I agree to the "),
                  TextSpan(
                    text: "Terms of Service",
                    style: TextStyle(
                      color: AppTheme.accentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: " and "),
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

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  LOGIN LINK
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildLoginLink() {
    return Center(
      child: GestureDetector(
        onTap: () =>
            Navigator.pushNamed(context, '/ngo-login'),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              "Already registered? ",
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
            Text(
              "Log In",
              style: TextStyle(
                color: AppTheme.accentColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  SECTION HEADER
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: AppTheme.accentColor.withOpacity(0.06),
        borderRadius:
        BorderRadius.circular(AppTheme.radiusSm),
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
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  LABEL
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(text, style: AppTheme.labelMd),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  TEXT FIELD
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    TextInputAction action = TextInputAction.next,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      textInputAction: action,
      maxLines: maxLines,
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
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  PASSWORD FIELD
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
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
              color: AppTheme.textSecondary
                  .withOpacity(0.5),
              size: 20,
            ),
            onPressed: onToggle,
          ),
        ),
      ),
      validator: validator,
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  PASSWORD STRENGTH
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildStrengthIndicator() {
    return Padding(
      padding:
      const EdgeInsets.only(top: 10, left: 4, right: 4),
      child: Row(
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
                color: _passwordStrengthColor
                    .withOpacity(0.1),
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
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  DROPDOWN
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required void Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.inputFill,
        borderRadius:
        BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: AppTheme.borderColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding:
            const EdgeInsets.only(left: 16, right: 8),
            child: Icon(
              icon,
              color: AppTheme.accentColor,
              size: 20,
            ),
          ),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: value,
              onChanged: onChanged,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 4,
                ),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppTheme.textSecondary,
              ),
              dropdownColor: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(
                AppTheme.radiusMd,
              ),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
              items: items
                  .map(
                    (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    e
                        .replaceAll('_', ' ')
                        .split(' ')
                        .map((w) =>
                    w[0].toUpperCase() +
                        w.substring(1))
                        .join(' '),
                  ),
                ),
              )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}