import 'package:flutter/material.dart';
import 'package:food_donate/Auth/signUp_screen.dart';
import 'package:food_donate/providers/ngo_provider.dart';
import 'package:food_donate/providers/user_provider.dart';
//import 'package:food_donate/services/fcm/fcm_ngo.dart'; // ← ADD THIS
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../apptheme.dart';
import '../fcm_ngo.dart';

class NgoDashboardScreen extends StatefulWidget {
  static const String routeName = '/ngo-dashboard';
  const NgoDashboardScreen({super.key});

  @override
  State<NgoDashboardScreen> createState() =>
      _NgoDashboardScreenState();
}

class _NgoDashboardScreenState extends State<NgoDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  final FCMNgo _fcmNgo = FCMNgo(); // ← ADD THIS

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
    _animController.forward();

    // ── FCM: Initialize after frame renders ──  ← ADD THIS BLOCK
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initFCM();
    });
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  FCM INITIALIZATION — ADD THIS METHOD
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Future<void> _initFCM() async {
    final ngo = Provider.of<NgoProvider>(context, listen: false).ngo;

    // Only proceed if NGO is logged in
    if (ngo != null && ngo.id.isNotEmpty) {
      await _fcmNgo.initFCM(ngo.id);
    } else {
      print("⚠️ NGO is null — FCM skipped.");
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _logout(BuildContext context) async {
    final confirm =
    await AppTheme.showLogoutDialog(context);
    if (confirm == true) {
      // ── Clear FCM on logout ──  ← ADD THIS LINE
      await _fcmNgo.clearOnLogout();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('x-auth-token');
      await prefs.remove('userid');
      await prefs.remove('ngoid');
      await prefs.remove('type');

      if (context.mounted) {
        Provider.of<UserProvider>(context, listen: false)
            .clearUser();
        Provider.of<NgoProvider>(context, listen: false)
            .clearNgo();
        Navigator.pushNamedAndRemoveUntil(
          context,
          DonorSignUpScreen.routeName,
              (route) => false,
        );
      }
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getGreetingEmoji() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '☀️';
    if (hour < 17) return '🌤️';
    return '🌙';
  }

  @override
  Widget build(BuildContext context) {
    final ngo = Provider.of<NgoProvider>(context).ngo;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          _buildHeader(context, ngo),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: RefreshIndicator(
                color: AppTheme.accentColor,
                onRefresh: () async {
                  setState(() {});
                  await Future.delayed(
                    const Duration(milliseconds: 500),
                  );
                },
                child: SingleChildScrollView(
                  physics:
                  const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding:
                  const EdgeInsets.only(bottom: 40),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildStatsGrid(ngo),
                      const SizedBox(height: 8),
                      _buildSectionHeader(
                        "Organization Info",
                        Icons.business_rounded,
                      ),
                      _buildOrgInfoCard(ngo),
                      _buildSectionHeader(
                        "Quick Actions",
                        Icons.bolt_rounded,
                      ),
                      _buildQuickActions(context),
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

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  REST OF YOUR EXISTING METHODS (UNCHANGED)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Widget _buildHeader(BuildContext context, dynamic ngo) {
    final ngoName = ngo.ngoName.isNotEmpty
        ? ngo.ngoName
        : 'Organization';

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
          padding:
          const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color:
                      Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                        Colors.white.withOpacity(0.25),
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        ngoName[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_getGreeting()} ${_getGreetingEmoji()}',
                          style: TextStyle(
                            color: Colors.white
                                .withOpacity(0.7),
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ngoName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.purpleColor
                          .withOpacity(0.25),
                      borderRadius:
                      BorderRadius.circular(8),
                    ),
                    child: Text(
                      "NGO",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _logout(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color:
                        Colors.white.withOpacity(0.12),
                        borderRadius:
                        BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: ngo.isVerified
                            ? AppTheme.successColor
                            .withOpacity(0.2)
                            : AppTheme.warningColor
                            .withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        ngo.isVerified
                            ? Icons.verified_rounded
                            : Icons.pending_rounded,
                        color: ngo.isVerified
                            ? AppTheme.successColor
                            : AppTheme.warningColor,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      ngo.isVerified
                          ? "Verified Organization"
                          : "Verification Pending",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius:
                        BorderRadius.circular(6),
                      ),
                      child: Text(
                        ngo.type.toUpperCase(),
                        style: TextStyle(
                          color:
                          Colors.white.withOpacity(0.8),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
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

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color:
              AppTheme.accentColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              size: 16,
              color: AppTheme.accentColor,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(dynamic ngo) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            children: [
              _buildStatCard(
                icon: Icons.people_rounded,
                label: "Members",
                value: ngo.totalMembers.toString(),
                color: AppTheme.accentColor,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                icon: Icons.volunteer_activism_rounded,
                label: "Volunteers",
                value: ngo.totalVolunteers.toString(),
                color: AppTheme.warningColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatCard(
                icon: Icons.verified_rounded,
                label: "Status",
                value: ngo.isVerified
                    ? "Verified"
                    : "Pending",
                color: ngo.isVerified
                    ? AppTheme.successColor
                    : AppTheme.warningColor,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                icon: Icons.category_rounded,
                label: "Category",
                value: ngo.category
                    .toString()
                    .replaceAll('_', ' ')
                    .split(' ')
                    .map((w) => w.isNotEmpty
                    ? '${w[0].toUpperCase()}${w.substring(1)}'
                    : '')
                    .join(' '),
                color: AppTheme.purpleColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrgInfoCard(dynamic ngo) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius:
          BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: AppTheme.borderColor.withOpacity(0.5),
          ),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Column(
          children: [
            _buildInfoTile(
              Icons.location_on_rounded,
              "Address",
              "${ngo.address}, ${ngo.city}, ${ngo.state} - ${ngo.pincode}",
              AppTheme.errorColor,
            ),
            _buildInfoDivider(),
            _buildInfoTile(
              Icons.phone_rounded,
              "Phone",
              ngo.phoneNumber,
              AppTheme.successColor,
            ),
            _buildInfoDivider(),
            _buildInfoTile(
              Icons.alternate_email_rounded,
              "Email",
              ngo.email,
              AppTheme.accentColor,
            ),
            if (ngo.website.isNotEmpty) ...[
              _buildInfoDivider(),
              _buildInfoTile(
                Icons.language_rounded,
                "Website",
                ngo.website,
                AppTheme.purpleColor,
              ),
            ],
            _buildInfoDivider(),
            _buildInfoTile(
              Icons.label_rounded,
              "Category",
              ngo.category
                  .toString()
                  .replaceAll('_', ' ')
                  .split(' ')
                  .map((w) => w.isNotEmpty
                  ? '${w[0].toUpperCase()}${w.substring(1)}'
                  : '')
                  .join(' '),
              AppTheme.warningColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(
      IconData icon,
      String label,
      String value,
      Color color,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isNotEmpty
                      ? value
                      : "Not provided",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        height: 1,
        color: AppTheme.borderColor.withOpacity(0.4),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _buildActionCard(
            icon: Icons.food_bank_rounded,
            title: "Browse Food Donations",
            subtitle: "View and accept available food donations",
            color: AppTheme.successColor,
            onTap: () {
              Navigator.pushNamed(context, '/ngo-food-list');
            },
          ),
          const SizedBox(height: 10),
          _buildActionCard(
            icon: Icons.checkroom_rounded,
            title: "Browse Cloth Donations",
            subtitle: "View and book available clothing items",
            color: const Color(0xFF6C63FF),
            onTap: () {
              Navigator.pushNamed(context, '/ngo-cloth-list');
            },
          ),
          const SizedBox(height: 10),
          _buildActionCard(
            icon: Icons.person_add_rounded,
            title: "Add Team Member",
            subtitle: "Expand your volunteer network",
            color: AppTheme.accentColor,
            onTap: () {},
          ),
          const SizedBox(height: 10),
          _buildActionCard(
            icon: Icons.history_rounded,
            title: "View History",
            subtitle: "Track past donations and activity",
            color: AppTheme.warningColor,
            onTap: () {},
          ),
          const SizedBox(height: 10),
          _buildActionCard(
            icon: Icons.analytics_rounded,
            title: "Impact Analytics",
            subtitle: "See your organization's reach and stats",
            color: AppTheme.purpleColor,
            onTap: () {},
          ),
        ],
      ),
    );
  }


  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius:
          BorderRadius.circular(AppTheme.radiusMd),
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
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppTheme.textSecondary
                          .withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppTheme.borderColor,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}