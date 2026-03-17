import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_donate/Auth/signUp_screen.dart';
import 'package:food_donate/dashboard/service_file.dart';
import 'package:food_donate/dashboard/user_profile.dart';
import 'package:food_donate/foodDonationScreen/foodDonationScreen.dart';
import 'package:food_donate/providers/ngo_provider.dart';
import 'package:food_donate/providers/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../apptheme.dart';
import '../firebase_msg.dart';
import '../foodDonationScreen/food_model.dart';
import 'chabot_screen.dart';

// ═══════════════════════════════════════════════════════════════
//  DESIGN TOKENS — Neumorphic / Claymorphic System
// ═══════════════════════════════════════════════════════════════
class _D {
  _D._();
  static const primary = Color(0xFF005DA7);
  static const primaryContainer = Color(0xFF2976C7);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryFixed = Color(0xFFD4E3FF);
  static const primaryFixedDim = Color(0xFFA4C9FF);
  static const headerDark = Color(0xFF1E3A5F);
  static const headerLight = Color(0xFF2A4F7A);
  static const secondary = Color(0xFF006B58);
  static const secondaryContainer = Color(0xFF67F7D5);
  static const onSecondaryContainer = Color(0xFF00705C);
  static const secondaryFixed = Color(0xFF6BFAD8);
  static const surface = Color(0xFFF6FAFE);
  static const surfaceDim = Color(0xFFD6DADE);
  static const surfaceContainer = Color(0xFFEAEEF2);
  static const surfaceContainerHigh = Color(0xFFE4E9ED);
  static const surfaceContainerHighest = Color(0xFFDFE3E7);
  static const surfaceContainerLow = Color(0xFFF0F4F8);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const onSurface = Color(0xFF171C1F);
  static const onSurfaceVariant = Color(0xFF414751);
  static const outline = Color(0xFF717783);
  static const outlineVariant = Color(0xFFC1C7D3);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const info = Color(0xFF3B82F6);
  static const purple = Color(0xFF8B5CF6);
  static const error = Color(0xFFBA1A1A);
  static const tertiary = Color(0xFF864A53);
  static const tertiaryFixed = Color(0xFFFFD9DD);
}

// ── Typography helpers ──
TextStyle _h(double s, {FontWeight w = FontWeight.w800, Color? c}) =>
    TextStyle(fontFamily: 'PlusJakartaSans', fontSize: s, fontWeight: w,
        color: c ?? _D.onSurface, letterSpacing: -0.3);

TextStyle _b(double s, {FontWeight w = FontWeight.w500, Color? c}) =>
    TextStyle(fontFamily: 'Inter', fontSize: s, fontWeight: w,
        color: c ?? _D.onSurface);

// ── Neumorphic Decorations ──
BoxDecoration _neuElevated({double r = 16, Color? color}) => BoxDecoration(
  color: color ?? _D.surface,
  borderRadius: BorderRadius.circular(r),
  boxShadow: [
    BoxShadow(color: _D.surfaceDim.withOpacity(0.65),
        blurRadius: 12, offset: const Offset(6, 6)),
    const BoxShadow(color: _D.surfaceContainerLowest,
        blurRadius: 12, offset: Offset(-6, -6)),
  ],
);

BoxDecoration _neuRecessed({double r = 16}) => BoxDecoration(
  borderRadius: BorderRadius.circular(r),
  gradient: const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE8ECF0), Color(0xFFF0F4F8), Color(0xFFFCFDFF)],
    stops: [0.0, 0.4, 1.0],
  ),
  border: Border.all(color: _D.surfaceContainerHigh.withOpacity(0.5)),
);

BoxDecoration _clayPrimary({double r = 16}) => BoxDecoration(
  borderRadius: BorderRadius.circular(r),
  gradient: const LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [_D.primary, _D.primaryContainer],
  ),
  boxShadow: [
    BoxShadow(color: _D.primary.withOpacity(0.25),
        blurRadius: 32, offset: const Offset(8, 16)),
  ],
  border: Border.all(color: Colors.white.withOpacity(0.1)),
);

BoxDecoration _claySecondary({double r = 12}) => BoxDecoration(
  color: _D.secondaryContainer,
  borderRadius: BorderRadius.circular(r),
  boxShadow: [
    BoxShadow(color: _D.secondary.withOpacity(0.15),
        blurRadius: 24, offset: const Offset(6, 12)),
  ],
);

BoxDecoration _glassCard({double r = 16}) => BoxDecoration(
  color: _D.surfaceContainerHighest.withOpacity(0.4),
  borderRadius: BorderRadius.circular(r),
  border: Border.all(color: _D.outlineVariant.withOpacity(0.15), width: 1.5),
);

// ═══════════════════════════════════════════════════════════════
//  DASHBOARD SCREEN
// ═══════════════════════════════════════════════════════════════
class DashboardScreen extends StatefulWidget {
  static const routeName = "/Dashboard";
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _currentNavIndex = 0;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _initDonorFCM();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _initDonorFCM() {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user != null) {
      FirebaseMsg().initFCM(user.id.toString(), 'donor');
    }
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await AppTheme.showLogoutDialog(context);
    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (context.mounted) {
        Provider.of<UserProvider>(context, listen: false).clearUser();
        Provider.of<NgoProvider>(context, listen: false).clearNgo();
        Navigator.pushNamedAndRemoveUntil(
            context, DonorSignUpScreen.routeName, (route) => false);
      }
    }
  }

  String _getGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getGreetingEmoji() {
    final h = DateTime.now().hour;
    if (h < 12) return '☀️';
    if (h < 17) return '🌤️';
    return '🌙';
  }

  static String _formatDate(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${m[d.month - 1]} ${d.day}, ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: _D.surface,
        body: Stack(
          children: [
            _bgAccents(),
            _currentNavIndex == 0
                ? _buildHomeBody(context, user.name, user.id)
                : const ProfileScreen(),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Chatbot FAB
            _buildChatbotFAB(context),
            const SizedBox(height: 12),
            // Main Donate FAB
            _buildDonateFAB(context),
          ],
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }

  Widget _bgAccents() => Stack(children: [
    Positioned(bottom: -100, left: -100,
        child: _blurOrb(_D.primaryFixed, 300)),
    Positioned(top: -100, right: -100,
        child: _blurOrb(_D.secondaryFixed, 300)),
  ]);

  Widget _blurOrb(Color c, double s) => IgnorePointer(
    child: Container(width: s, height: s, decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
          colors: [c.withOpacity(0.18), c.withOpacity(0.0)]),
    )),
  );

  // ─── HOME BODY ───
  Widget _buildHomeBody(BuildContext ctx, String userName, String userId) {
    return Column(children: [
      _buildHeader(ctx, userName),
      Expanded(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: RefreshIndicator(
            color: _D.primary,
            onRefresh: () async {
              setState(() {});
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // ── Impact Grid ──
                  _sectionLabel('Your impact', Icons.show_chart_rounded),
                  _NeuImpactGrid(userId: userId),

                  // ── Quick Actions ──
                  _sectionLabel('Quick actions', Icons.grid_view_rounded),
                  _QuickActionsGrid(
                    onDonateFood: () => Navigator.pushNamed(
                        ctx, DonateFoodScreen.routeName),
                  ),

                  // ── Live Donation Status ──
                  _sectionLabel('Live donation status',
                      Icons.access_time_rounded),
                  _LiveDonationStatus(userId: userId),

                  // ── Today's Donations ──
                  _sectionLabel("Today's donations",
                      Icons.today_rounded,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _D.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(_formatDate(DateTime.now()),
                            style: _b(11, w: FontWeight.w600,
                                c: _D.primary)),
                      )),
                  _NeuTodaysDonations(userId: userId),

                  // ── Upcoming Pickups ──
                  _sectionLabel('Upcoming Pickups',
                      Icons.local_shipping_outlined),
                  _NeuPickupCarousel(userId: userId),

                  // ── Recent Activity ──
                  _sectionLabel('Recent activity',
                      Icons.history_rounded,
                      trailing: GestureDetector(
                        onTap: () {},
                        child: Text('See all',
                            style: _b(12, w: FontWeight.w600,
                                c: _D.info)),
                      )),
                  _NeuRecentActivity(userId: userId),

                  // ── Achievements ──
                  _sectionLabel('Achievements',
                      Icons.emoji_events_rounded,
                      trailing: GestureDetector(
                        onTap: () {},
                        child: Text('All badges',
                            style: _b(12, w: FontWeight.w600,
                                c: _D.info)),
                      )),
                  const _AchievementsBanner(),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    ]);
  }


  // New Chatbot FAB
  Widget _buildChatbotFAB(BuildContext ctx) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF059669)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: 'chatbot_fab',
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: const CircleBorder(),
        onPressed: () {
          showDialog(
            context: ctx,
            builder: (context) => const ChatbotPopup(),
          );
        },
        child: const Icon(Icons.chat_bubble_rounded,
            color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildDonateFAB(BuildContext ctx) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
            colors: [_D.headerDark, _D.headerLight]),
        boxShadow: [
          BoxShadow(
            color: _D.headerDark.withOpacity(0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FloatingActionButton(
        heroTag: 'donate_fab',
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: const CircleBorder(),
        onPressed: () =>
            Navigator.pushNamed(ctx, DonateFoodScreen.routeName),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
      ),
    );
  }




  // ─── SECTION LABEL ───
  Widget _sectionLabel(String title, IconData icon, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: _D.primaryFixed.withOpacity(0.6),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(icon, size: 14, color: _D.info),
        ),
        const SizedBox(width: 10),
        Text(title, style: _b(15, w: FontWeight.w600)),
        const Spacer(),
        if (trailing != null) trailing,
      ]),
    );
  }

  // ─── HEADER ───
  Widget _buildHeader(BuildContext ctx, String userName) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [_D.headerDark, _D.headerLight],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(children: [
            // ── Top Row ──
            Row(children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: Colors.white.withOpacity(0.28), width: 1.5),
                ),
                child: Center(child: Text(
                  userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                  style: const TextStyle(color: Colors.white,
                      fontSize: 18, fontWeight: FontWeight.w500),
                )),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${_getGreeting()} ${_getGreetingEmoji()}',
                      style: TextStyle(color: Colors.white.withOpacity(0.65),
                          fontSize: 12)),
                  Text(userName, style: const TextStyle(color: Colors.white,
                      fontSize: 17, fontWeight: FontWeight.w500),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              )),
              _headerIconBtn(Icons.notifications_none_rounded,
                  onTap: () {}, showDot: true),
              const SizedBox(width: 8),
              _headerIconBtn(Icons.logout_rounded,
                  onTap: () => _logout(ctx)),
            ]),

            // ── Streak Bar ──
            const SizedBox(height: 14),
            _buildStreakBar(),
            const SizedBox(height: 20),
          ]),
        ),
      ),
    );
  }

  Widget _headerIconBtn(IconData icon,
      {VoidCallback? onTap, bool showDot = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
                color: Colors.white.withOpacity(0.15), width: 0.5),
          ),
          child: Icon(icon, color: Colors.white.withOpacity(0.85), size: 18),
        ),
        if (showDot)
          Positioned(top: 5, right: 5,
            child: Container(width: 7, height: 7,
                decoration: BoxDecoration(
                  color: _D.warning, shape: BoxShape.circle,
                  border: Border.all(color: _D.headerDark, width: 1.5),
                )),
          ),
      ]),
    );
  }

  Widget _buildStreakBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.12), width: 0.5),
      ),
      child: Row(children: [
        const Text('🔥', style: TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Donation streak',
                style: TextStyle(fontSize: 11,
                    color: Colors.white.withOpacity(0.6))),
            const Text('5 weeks in a row',
                style: TextStyle(fontSize: 14,
                    fontWeight: FontWeight.w500, color: Colors.white)),
          ],
        )),
        Row(children: List.generate(7, (i) {
          Color c;
          if (i < 4) {
            c = _D.success;
          } else if (i == 4) {
            c = _D.warning;
          } else {
            c = Colors.white.withOpacity(0.18);
          }
          return Container(
            width: 22, height: 6,
            margin: const EdgeInsets.only(left: 4),
            decoration: BoxDecoration(
                color: c, borderRadius: BorderRadius.circular(3)),
          );
        })),
      ]),
    );
  }

  // ─── FAB ───
  Widget _buildFAB(BuildContext ctx) {
    return Container(
      width: 52, height: 52,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
            colors: [_D.headerDark, _D.headerLight]),
        boxShadow: [
          BoxShadow(color: _D.headerDark.withOpacity(0.35),
              blurRadius: 12, offset: const Offset(0, 3)),
        ],
      ),
      child: FloatingActionButton(
        backgroundColor: Colors.transparent,
        elevation: 0,
        shape: const CircleBorder(),
        onPressed: () =>
            Navigator.pushNamed(ctx, DonateFoodScreen.routeName),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
      ),
    );
  }

  // ─── BOTTOM NAV ───
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: _D.surfaceContainerLowest,
        border: Border(top: BorderSide(
            color: _D.outlineVariant.withOpacity(0.25), width: 0.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04),
              blurRadius: 10, offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _navItem(Icons.home_outlined, Icons.home_rounded, 'Home', 0),
              const SizedBox(width: 56),
              _navItem(Icons.person_outline_rounded,
                  Icons.person_rounded, 'Profile', 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, IconData activeIcon, String label, int idx) {
    final active = _currentNavIndex == idx;
    return GestureDetector(
      onTap: () {
        if (_currentNavIndex != idx) setState(() => _currentNavIndex = idx);
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: active ? _D.info.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(active ? activeIcon : icon, size: 22,
              color: active ? _D.info : _D.outline),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 9,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? _D.info : _D.outline)),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  IMPACT GRID (2×2 Neumorphic)
// ═══════════════════════════════════════════════════════════════
class _NeuImpactGrid extends StatelessWidget {
  final String userId;
  const _NeuImpactGrid({required this.userId});

  @override
  Widget build(BuildContext context) {
    final svc = FoodDonationService();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        Expanded(child: Column(children: [
          // Total Donations
          FutureBuilder<int>(
            future: svc.getTotalDonations(userId),
            builder: (ctx, snap) {
              final v = snap.hasData ? snap.data.toString() : '—';
              return _impactCard('Total donations', v, 'all time',
                  '↑ this month', _D.success);
            },
          ),
          const SizedBox(height: 10),
          // NGOs Helped
          _impactCard('NGOs helped', '7', 'organisations',
              '2 nearby', _D.warning),
        ])),
        const SizedBox(width: 10),
        Expanded(child: Column(children: [
          // Food Donated
          FutureBuilder<double>(
            future: svc.getTotalQuantityDonated(userId),
            builder: (ctx, snap) {
              final kg = snap.hasData
                  ? snap.data!.toStringAsFixed(0)
                  : '—';
              return _impactCard('Food donated', '$kg kg', 'meals served',
                  'eco impact', _D.success);
            },
          ),
          const SizedBox(height: 10),
          // Carbon Saved
          FutureBuilder<double>(
            future: svc.getTotalQuantityDonated(userId),
            builder: (ctx, snap) {
              final co2 = snap.hasData
                  ? (snap.data! * 0.13).toStringAsFixed(0)
                  : '—';
              return _impactCard('Carbon saved', '$co2 kg', 'CO₂ equivalent',
                  'eco impact', _D.success);
            },
          ),
        ])),
      ]),
    );
  }

  Widget _impactCard(String label, String value, String sub,
      String badge, Color badgeColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _neuElevated(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: _b(11, c: _D.onSurfaceVariant)),
        const SizedBox(height: 4),
        Text(value, style: _h(26, w: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(sub, style: _b(11, c: _D.onSurfaceVariant)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: badgeColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(badge,
              style: _b(10, w: FontWeight.w600, c: badgeColor)),
        ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  QUICK ACTIONS (4‑column Neumorphic grid)
// ═══════════════════════════════════════════════════════════════
class _QuickActionsGrid extends StatelessWidget {
  final VoidCallback onDonateFood;
  const _QuickActionsGrid({required this.onDonateFood});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        _qa(Icons.add_rounded, 'Donate\nfood',
            _D.success.withOpacity(0.12), _D.success,
            onTap: onDonateFood),
        const SizedBox(width: 8),
        _qa(Icons.checkroom_rounded, 'Donate\nclothes',
            _D.info.withOpacity(0.12), _D.info,
            onTap: () => Navigator.pushNamed(context, '/donate-clothes')),
        const SizedBox(width: 8),
        _qa(Icons.description_outlined, 'My\nhistory',
            _D.warning.withOpacity(0.12), _D.warning,
            onTap: () => _snack(context, 'Coming soon!')),
        const SizedBox(width: 8),
        _qa(Icons.groups_rounded, 'Find\nNGOs',
            _D.purple.withOpacity(0.12), _D.purple,
            onTap: () => _snack(context, 'Coming soon!')),
      ]),
    );
  }

  void _snack(BuildContext ctx, String msg) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: _D.headerDark,
    ));
  }

  Widget _qa(IconData icon, String label, Color bg, Color fg,
      {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: _neuElevated(),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                  color: bg, borderRadius: BorderRadius.circular(9)),
              child: Icon(icon, color: fg, size: 18),
            ),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center,
                style: _b(10, c: _D.onSurfaceVariant)),
          ]),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  LIVE DONATION STATUS (Submitted → Delivered)
// ═══════════════════════════════════════════════════════════════
class _LiveDonationStatus extends StatelessWidget {
  final String userId;
  const _LiveDonationStatus({required this.userId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FoodDonation>>(
      future: FoodDonationService().getPendingDonations(userId),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 100,
              child: Center(child: CircularProgressIndicator(
                  color: _D.primary, strokeWidth: 2.5)));
        }
        if (!snap.hasData || snap.data!.isEmpty) {
          return const _NeuEmptyState(
            icon: Icons.check_circle_outline_rounded,
            title: 'All caught up!',
            subtitle: 'No active donations in transit right now.',
            iconColor: _D.success,
          );
        }

        final d = snap.data!.first;
        final isDelivered = d.isConfirmed;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: _neuElevated(),
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              // ── Header ──
              Row(children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    color: _D.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                      child: Text('🍿', style: TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 10),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${d.foodItemsSummary} — ${d.totalQuantityKg} kg',
                        style: _b(13, w: FontWeight.w600),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('${d.formattedDate}, ${d.formattedTime} pickup',
                        style: _b(11, c: _D.onSurfaceVariant)),
                  ],
                )),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDelivered
                        ? _D.success.withOpacity(0.12)
                        : _D.warning.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    isDelivered ? 'Delivered' : d.status,
                    style: _b(10, w: FontWeight.w600,
                        c: isDelivered ? _D.success : _D.warning),
                  ),
                ),
              ]),

              const SizedBox(height: 18),

              // ── Steps: Submitted → Delivered ──
              Row(children: [
                _stepDot(true, 'Submitted'),
                Expanded(child: Container(height: 2,
                    margin: const EdgeInsets.only(bottom: 18),
                    color: isDelivered ? _D.success : _D.outlineVariant)),
                _stepDot(isDelivered, 'Delivered'),
              ]),

              const SizedBox(height: 12),

              // ── Info Banner ──
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: _D.success.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: _D.success.withOpacity(0.15)),
                ),
                child: Row(children: [
                  Icon(Icons.phone_outlined,
                      color: _D.success, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isDelivered
                          ? 'Donation successfully delivered! 🎉'
                          : 'Volunteer will arrive at ${d.formattedTime}',
                      style: _b(12, c: _D.success),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _stepDot(bool done, String label) {
    return Column(children: [
      Container(
        width: 24, height: 24,
        decoration: BoxDecoration(
          color: done ? _D.success : _D.surfaceContainerLow,
          shape: BoxShape.circle,
          border: done
              ? null
              : Border.all(color: _D.outlineVariant, width: 0.5),
        ),
        child: Center(child: done
            ? const Icon(Icons.check, color: Colors.white, size: 14)
            : Text('2', style: _b(9, w: FontWeight.w600,
            c: _D.onSurfaceVariant))),
      ),
      const SizedBox(height: 4),
      Text(label, style: _b(9, c: _D.onSurfaceVariant)),
    ]);
  }
}

// ═══════════════════════════════════════════════════════════════
//  TODAY'S DONATIONS
// ═══════════════════════════════════════════════════════════════
class _NeuTodaysDonations extends StatelessWidget {
  final String userId;
  const _NeuTodaysDonations({required this.userId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FoodDonation>>(
      future: FoodDonationService().getTodaysDonations(userId),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 120,
              child: Center(child: CircularProgressIndicator(
                  color: _D.primary, strokeWidth: 2.5)));
        }
        if (!snap.hasData || snap.data!.isEmpty) {
          return const _NeuEmptyState(
            icon: Icons.calendar_today_rounded,
            title: 'No donations today',
            subtitle: 'Start making a difference — schedule your first!',
            iconColor: _D.warning,
          );
        }

        final list = snap.data!;
        final totalKg = list.fold<double>(0, (s, d) => s + d.totalQuantityKg);

        return Column(children: [
          // ── Summary Banner ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  _D.success.withOpacity(0.08),
                  _D.primary.withOpacity(0.05),
                ]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _D.success.withOpacity(0.2)),
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _D.success.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.celebration_rounded,
                      color: _D.success, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${list.length} '
                        '${list.length == 1 ? "donation" : "donations"} today!',
                        style: _b(14, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('Total: ${totalKg.toStringAsFixed(1)} kg donated',
                        style: _b(12, c: _D.onSurfaceVariant)),
                  ],
                )),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _NeuDonationCard(donation: list[i]),
          ),
        ]);
      },
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  DONATION CARD (Neumorphic)
// ═══════════════════════════════════════════════════════════════
class _NeuDonationCard extends StatelessWidget {
  final FoodDonation donation;
  const _NeuDonationCard({required this.donation});

  @override
  Widget build(BuildContext context) {
    final statusClr = donation.isConfirmed ? _D.success : _D.warning;

    return Container(
      decoration: _neuElevated(),
      child: Row(children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            bottomLeft: Radius.circular(16),
          ),
          child: Image.network(donation.displayImage,
              width: 96, height: 96, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                  width: 96, height: 96,
                  color: _D.surfaceContainerHigh,
                  child: const Icon(Icons.image_not_supported_outlined,
                      color: _D.outline))),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(donation.eventManagerName,
                      style: _b(14, w: FontWeight.w600),
                      maxLines: 1, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusClr.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: statusClr.withOpacity(0.2)),
                    ),
                    child: Text(donation.status,
                        style: _b(10, w: FontWeight.w700, c: statusClr)),
                  ),
                ]),
                const SizedBox(height: 8),
                _info(Icons.restaurant_rounded,
                    donation.foodItemsSummary),
                const SizedBox(height: 4),
                Row(children: [
                  _info(Icons.scale_rounded,
                      '${donation.totalQuantityKg} kg'),
                  const SizedBox(width: 14),
                  _info(Icons.access_time_rounded,
                      donation.formattedTime),
                ]),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  Widget _info(IconData ic, String t) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(ic, size: 13, color: _D.onSurfaceVariant),
      const SizedBox(width: 4),
      Flexible(child: Text(t, style: _b(12, c: _D.onSurfaceVariant),
          maxLines: 1, overflow: TextOverflow.ellipsis)),
    ],
  );
}

// ═══════════════════════════════════════════════════════════════
//  PICKUP CAROUSEL
// ═══════════════════════════════════════════════════════════════
class _NeuPickupCarousel extends StatelessWidget {
  final String userId;
  const _NeuPickupCarousel({required this.userId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FoodDonation>>(
      future: FoodDonationService().getPendingDonations(userId),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 200,
              child: Center(child: CircularProgressIndicator(
                  color: _D.primary, strokeWidth: 2.5)));
        }
        if (!snap.hasData || snap.data!.isEmpty) {
          return const _NeuEmptyState(
            icon: Icons.local_shipping_outlined,
            title: 'No pending pickups',
            subtitle: 'All caught up! Schedule a new donation.',
            iconColor: _D.info,
          );
        }

        final list = snap.data!.take(3).toList();
        return SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) => _NeuPickupCard(donation: list[i]),
          ),
        );
      },
    );
  }
}

class _NeuPickupCard extends StatelessWidget {
  final FoodDonation donation;
  const _NeuPickupCard({required this.donation});

  @override
  Widget build(BuildContext context) {
    final sc = donation.isConfirmed ? _D.success : _D.warning;

    return Container(
      width: 250,
      decoration: _neuElevated(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Stack(children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16)),
                child: Image.network(donation.displayImage,
                    width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        color: _D.surfaceContainerHigh,
                        child: const Center(child: Icon(Icons.image_outlined,
                            color: _D.outline)))),
              ),
              Positioned.fill(child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.15)],
                  ),
                ),
              )),
              Positioned(top: 10, right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: sc.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(donation.status,
                      style: _b(10, w: FontWeight.w700,
                          c: Colors.white)),
                ),
              ),
            ]),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 13, color: _D.primary),
                    const SizedBox(width: 6),
                    Expanded(child: Text(
                        '${donation.formattedDate}, ${donation.formattedTime}',
                        style: _b(12, w: FontWeight.w600),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.restaurant_rounded,
                        size: 13, color: _D.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Expanded(child: Text(
                        '${donation.totalQuantityKg} kg · '
                            '${donation.foodItems.length} items',
                        style: _b(12, c: _D.onSurfaceVariant),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  RECENT ACTIVITY (Neumorphic)
// ═══════════════════════════════════════════════════════════════
class _NeuRecentActivity extends StatelessWidget {
  final String userId;
  const _NeuRecentActivity({required this.userId});

  IconData _getFoodIcon(FoodDonation d) {
    if (d.foodItems.isEmpty) return Icons.restaurant_rounded;
    final n = d.foodItems[0].name.toLowerCase();
    if (n.contains('rice') || n.contains('biryani')) {
      return Icons.rice_bowl_rounded;
    }
    if (n.contains('bread') || n.contains('roti')) {
      return Icons.bakery_dining_rounded;
    }
    if (n.contains('sweet') || n.contains('dessert')) {
      return Icons.cake_rounded;
    }
    return Icons.restaurant_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FoodDonation>>(
      future: FoodDonationService().getAllDonations(userId),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator(
                  color: _D.primary, strokeWidth: 2.5)));
        }
        if (!snap.hasData || snap.data!.isEmpty) {
          return const _NeuEmptyState(
            icon: Icons.history_rounded,
            title: 'No activity yet',
            subtitle: 'Your donation history will appear here.',
            iconColor: _D.purple,
          );
        }

        final list = snap.data!.take(5).toList();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: _neuElevated(),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: List.generate(list.length, (i) {
                return Column(children: [
                  _NeuActivityTile(
                      donation: list[i],
                      foodIcon: _getFoodIcon(list[i]),
                      timeAgo: _timeAgo(list[i])),
                  if (i < list.length - 1)
                    Divider(height: 1,
                        color: _D.outlineVariant.withOpacity(0.25)),
                ]);
              }),
            ),
          ),
        );
      },
    );
  }

  String _timeAgo(FoodDonation d) {
    try {
      final diff = DateTime.now().difference(DateTime.parse(d.formattedDate));
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return d.formattedDate;
    } catch (_) {
      return d.formattedDate;
    }
  }
}

class _NeuActivityTile extends StatelessWidget {
  final FoodDonation donation;
  final IconData foodIcon;
  final String timeAgo;

  const _NeuActivityTile({
    required this.donation,
    required this.foodIcon,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    final sc = donation.isConfirmed ? _D.success : _D.warning;
    final Color iconBg;
    final Color iconFg;

    if (donation.isConfirmed) {
      iconBg = _D.success.withOpacity(0.12);
      iconFg = _D.success;
    } else {
      iconBg = _D.warning.withOpacity(0.12);
      iconFg = _D.warning;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
                color: iconBg, borderRadius: BorderRadius.circular(9)),
            child: Icon(
                donation.isConfirmed
                    ? Icons.check_box_outlined
                    : Icons.schedule_rounded,
                color: iconFg, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(donation.eventManagerName,
                  style: _b(12, w: FontWeight.w600),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 1),
              Text('${donation.foodItemsSummary} · ${donation.totalQuantityKg} kg',
                  style: _b(11, c: _D.onSurfaceVariant),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          )),
          Text(timeAgo, style: _b(10, c: _D.outline)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  ACHIEVEMENTS BANNER
// ═══════════════════════════════════════════════════════════════
class _AchievementsBanner extends StatelessWidget {
  const _AchievementsBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: [
        // ── Claim Badge ──
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: _D.warning.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _D.warning.withOpacity(0.25)),
          ),
          child: Row(children: [
            const Text('🏆', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New badge ready to claim!',
                    style: _b(13, w: FontWeight.w600, c: _D.warning)),
                const SizedBox(height: 2),
                Text('Complete 5 donations to unlock',
                    style: _b(11,
                        c: _D.warning.withOpacity(0.8))),
              ],
            )),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: const Text('Badge claimed! 🎉'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: _D.headerDark,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ));
              },
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _D.warning,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text('Claim',
                    style: _b(11, w: FontWeight.w600,
                        c: Colors.white)),
              ),
            ),
          ]),
        ),

        const SizedBox(height: 14),

        // ── Glass info cards ──
        Row(children: [
          Expanded(child: Container(
            padding: const EdgeInsets.all(14),
            decoration: _glassCard(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: _claySecondary(r: 8),
                  child: const Icon(Icons.verified_user_outlined,
                      color: _D.onSecondaryContainer, size: 16),
                ),
                const SizedBox(height: 10),
                Text('Secure Data', style: _h(12, w: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('End‑to‑end encrypted profile storage.',
                    style: _b(10, c: _D.onSurfaceVariant)),
              ],
            ),
          )),
          const SizedBox(width: 12),
          Expanded(child: Container(
            padding: const EdgeInsets.all(14),
            decoration: _glassCard(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: _claySecondary(r: 8),
                  child: const Icon(Icons.favorite_outlined,
                      color: _D.onSecondaryContainer, size: 16),
                ),
                const SizedBox(height: 10),
                Text('Track Impact', style: _h(12, w: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('See how your donations help others.',
                    style: _b(10, c: _D.onSurfaceVariant)),
              ],
            ),
          )),
        ]),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  EMPTY STATE (Neumorphic)
// ═══════════════════════════════════════════════════════════════
class _NeuEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;

  const _NeuEmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: _neuElevated(),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 32, color: iconColor),
          ),
          const SizedBox(height: 16),
          Text(title, style: _b(15, w: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center,
              style: _b(13, c: _D.onSurfaceVariant)),
        ]),
      ),
    );
  }
}