import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_donate/providers/ngo_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import 'ngo_food_model.dart';
import 'ngo_food_service.dart';

class NgoFoodDetailScreen extends StatefulWidget {
  static const String routeName = '/ngo-food-detail';
  final NearbyFoodDonation donation;

  const NgoFoodDetailScreen({super.key, required this.donation});

  @override
  State<NgoFoodDetailScreen> createState() => _NgoFoodDetailScreenState();
}

class _NgoFoodDetailScreenState extends State<NgoFoodDetailScreen>
    with TickerProviderStateMixin {
  final NgoFoodService _service = NgoFoodService();
  bool _isBooking = false;

  // ── Design tokens ──
  static const Color _primary = Color(0xFF1E3A5F);
  static const Color _accent = Color(0xFF3B82F6);
  static const Color _green = Color(0xFF10B981);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _red = Color(0xFFEF4444);
  static const Color _bg = Color(0xFFF0F4F8);
  static const Color _card = Colors.white;
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _textMuted = Color(0xFF94A3B8);
  static const Color _border = Color(0xFFE2E8F0);

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;
  late final AnimationController _slideCtrl;
  late final Animation<Offset> _slideAnim;
  late final AnimationController _btnCtrl;
  late final Animation<double> _btnAnim;

  NearbyFoodDonation get d => widget.donation;

  @override
  void initState() {
    super.initState();

    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));

    _btnCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _btnAnim = CurvedAnimation(parent: _btnCtrl, curve: Curves.elasticOut);

    Future.delayed(const Duration(milliseconds: 150), () {
      _fadeCtrl.forward();
      _slideCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 400), () => _btnCtrl.forward());
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _slideCtrl.dispose();
    _btnCtrl.dispose();
    super.dispose();
  }

  Future<void> _bookFood() async {
    HapticFeedback.mediumImpact();

    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (ctx) => _BookingDialog(
        eventName: d.eventManagerName,
        quantityKg: d.totalQuantityKg,
        primary: _primary,
        accent: _accent,
        green: _green,
      ),
    );

    if (confirmed != true) return;

    setState(() => _isBooking = true);

    try {
      final ngo = Provider.of<NgoProvider>(context, listen: false).ngo;
      await _service.bookFood(
        foodId: d.id,
        ngoId: ngo.id,
        ngoName: ngo.ngoName,
      );

      if (mounted) {
        HapticFeedback.heavyImpact();
        _showSuccessSnack('Food booked successfully!');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        HapticFeedback.vibrate();
        _showErrorSnack('Booking failed: $e');
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  void _showSuccessSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Text(msg, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
        ]),
        backgroundColor: _green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  void _showErrorSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
            child: const Icon(Icons.error_outline_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14))),
        ]),
        backgroundColor: _red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = d.displayImage.isNotEmpty;

    return Scaffold(
      backgroundColor: _bg,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // ── Main Scrollable Content ──
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Hero AppBar ──
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                stretch: true,
                backgroundColor: _primary,
                systemOverlayStyle: SystemUiOverlayStyle.light,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: _GlassButton(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: _GlassButton(
                      onTap: () {},
                      child: const Icon(Icons.share_rounded, color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Image or gradient
                      hasImage
                          ? Image.network(
                        d.displayImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _HeroPlaceholder(primary: _primary),
                      )
                          : _HeroPlaceholder(primary: _primary),

                      // Bottom gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.3, 1.0],
                            colors: [
                              Colors.transparent,
                              _primary.withOpacity(0.92),
                            ],
                          ),
                        ),
                      ),

                      // Headline inside hero
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Status badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _green.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                Container(
                                  width: 6, height: 6,
                                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 6),
                                const Text('Available', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                              ]),
                            ),
                            const SizedBox(height: 8),

                            Text(
                              d.eventManagerName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(children: [
                              const Icon(Icons.place_rounded, color: Colors.white60, size: 14),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  d.address,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                ),
                              ),
                              if (d.distanceText.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: Colors.white.withOpacity(0.25)),
                                  ),
                                  child: Text(
                                    d.distanceText,
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Body ──
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Quick Stats ──
                          _buildStatsRow(),
                          const SizedBox(height: 20),

                          // ── Time Info ──
                          _buildTimeInfo(),
                          const SizedBox(height: 20),

                          // ── Contact Card ──
                          _buildContactCard(),
                          const SizedBox(height: 20),

                          // ── Food Items Header ──
                          Row(
                            children: [
                              Container(
                                width: 4, height: 22,
                                decoration: BoxDecoration(
                                  color: _accent,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Food Items',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: _textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _accent.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${d.foodItems.length} items',
                                  style: TextStyle(
                                    color: _accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // ── Food Item Cards ──
                          ...d.foodItems.asMap().entries.map((e) => _AnimatedFoodCard(
                            item: e.value,
                            index: e.key,
                            accent: _accent,
                            green: _green,
                            amber: _amber,
                            red: _red,
                            border: _border,
                            textPrimary: _textPrimary,
                            textSecondary: _textSecondary,
                            textMuted: _textMuted,
                          )),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── Floating Book Button ──
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: ScaleTransition(
              scale: _btnAnim,
              child: _buildBookButton(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(children: [
      _StatTile(
        icon: Icons.scale_rounded,
        value: '${d.totalQuantityKg} kg',
        label: 'Total Weight',
        color: _accent,
        bg: _accent.withOpacity(0.08),
      ),
      const SizedBox(width: 10),
      _StatTile(
        icon: Icons.restaurant_rounded,
        value: '${d.foodItems.length}',
        label: 'Food Items',
        color: const Color(0xFFF59E0B),
        bg: const Color(0xFFFFF8E1),
      ),
      const SizedBox(width: 10),
      _StatTile(
        icon: Icons.people_alt_rounded,
        value: '~${(d.totalQuantityKg * 2.5).toStringAsFixed(0)}',
        label: 'Est. Serves',
        color: _green,
        bg: _green.withOpacity(0.08),
      ),
    ]);
  }

  Widget _buildTimeInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _primary.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.access_time_rounded, color: _primary, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Posted', style: TextStyle(fontSize: 11, color: _textMuted, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(d.timeAgo, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _textPrimary)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _green.withOpacity(0.2)),
          ),
          child: Text('Active', style: TextStyle(color: _green, fontWeight: FontWeight.w700, fontSize: 12)),
        ),
      ]),
    );
  }

  Widget _buildContactCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: _accent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.contact_phone_rounded, color: _accent, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('Contact Information',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _textPrimary)),
          ]),

          const SizedBox(height: 14),
          Container(height: 1, color: _border),
          const SizedBox(height: 14),

          _ContactRow(
            icon: Icons.phone_rounded,
            label: 'Primary Phone',
            value: d.phoneNumber,
            color: _accent,
          ),

          if (d.alternativePhoneNumber != null && d.alternativePhoneNumber!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _ContactRow(
              icon: Icons.phone_android_rounded,
              label: 'Alternative Phone',
              value: d.alternativePhoneNumber!,
              color: const Color(0xFF8B5CF6),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBookButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      decoration: BoxDecoration(
        color: _card,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 24, offset: const Offset(0, -6)),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: _isBooking ? null : _bookFood,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: _primary.withOpacity(0.45),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _isBooking
                  ? const SizedBox(
                key: ValueKey('loading'),
                width: 22, height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
              )
                  : Row(
                key: const ValueKey('idle'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.food_bank_rounded, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Book This Donation',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════
//  Sub-Widgets
// ════════════════════════════════════════════════

class _GlassButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  const _GlassButton({required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.25)),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _HeroPlaceholder extends StatelessWidget {
  final Color primary;
  const _HeroPlaceholder({required this.primary});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, primary.withBlue(120)],
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -40, right: -40,
            child: Container(
              width: 180, height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            bottom: 0, left: -30,
            child: Container(
              width: 140, height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.04),
              ),
            ),
          ),
          const Center(
            child: Icon(Icons.fastfood_rounded, size: 72, color: Colors.white30),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color bg;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.15)),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: color, letterSpacing: -0.5)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
              textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 16, color: color),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
        ]),
      ),
      Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.call_rounded, size: 16, color: color),
      ),
    ]);
  }
}

class _AnimatedFoodCard extends StatefulWidget {
  final NearbyFoodItem item;
  final int index;
  final Color accent, green, amber, red, border, textPrimary, textSecondary, textMuted;

  const _AnimatedFoodCard({
    required this.item,
    required this.index,
    required this.accent,
    required this.green,
    required this.amber,
    required this.red,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  @override
  State<_AnimatedFoodCard> createState() => _AnimatedFoodCardState();
}

class _AnimatedFoodCardState extends State<_AnimatedFoodCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: 250 + widget.index * 80), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: _FoodItemCard(
          item: widget.item,
          accent: widget.accent,
          green: widget.green,
          amber: widget.amber,
          red: widget.red,
          border: widget.border,
          textPrimary: widget.textPrimary,
          textSecondary: widget.textSecondary,
          textMuted: widget.textMuted,
        ),
      ),
    );
  }
}

class _FoodItemCard extends StatelessWidget {
  final NearbyFoodItem item;
  final Color accent, green, amber, red, border, textPrimary, textSecondary, textMuted;

  const _FoodItemCard({
    required this.item,
    required this.accent,
    required this.green,
    required this.amber,
    required this.red,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd MMM, hh:mm a');
    final hasImg = item.images.isNotEmpty;

    Color freshnessColor;
    String freshnessLabel;
    if (item.freshnessScore >= 7) {
      freshnessColor = green;
      freshnessLabel = 'Fresh';
    } else if (item.freshnessScore >= 4) {
      freshnessColor = amber;
      freshnessLabel = 'Moderate';
    } else {
      freshnessColor = red;
      freshnessLabel = 'Low';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: hasImg
                      ? Image.network(
                    item.images.first,
                    width: 80, height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder(),
                  )
                      : _placeholder(),
                ),
                // Freshness indicator dot
                Positioned(
                  top: 5, right: 5,
                  child: Container(
                    width: 10, height: 10,
                    decoration: BoxDecoration(
                      color: freshnessColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + freshness
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(item.name,
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: textPrimary,
                                letterSpacing: -0.2)),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: freshnessColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: freshnessColor.withOpacity(0.3)),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.eco_rounded, size: 11, color: freshnessColor),
                          const SizedBox(width: 3),
                          Text(freshnessLabel,
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: freshnessColor)),
                        ]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Weight + Score row
                  Row(children: [
                    _MetaChip(
                      icon: Icons.scale_rounded,
                      text: '${item.quantityKg} kg',
                      color: accent,
                      bg: accent.withOpacity(0.07),
                    ),
                    const SizedBox(width: 8),
                    _MetaChip(
                      icon: Icons.star_rounded,
                      text: '${item.freshnessScore}/10',
                      color: freshnessColor,
                      bg: freshnessColor.withOpacity(0.07),
                    ),
                  ]),
                  const SizedBox(height: 8),

                  // Time info
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: border),
                    ),
                    child: Column(children: [
                      _TimeRow(
                        icon: Icons.restaurant_rounded,
                        label: 'Prepared',
                        value: df.format(item.preparationTime),
                        color: accent,
                        textMuted: textMuted,
                        textSecondary: textSecondary,
                      ),
                      const SizedBox(height: 6),
                      _TimeRow(
                        icon: Icons.timer_off_rounded,
                        label: 'Expires',
                        value: df.format(item.expiryExpectedTime),
                        color: red,
                        textMuted: textMuted,
                        textSecondary: textSecondary,
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 80, height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.lunch_dining_rounded, color: Color(0xFFCBD5E1), size: 32),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color, bg;

  const _MetaChip({required this.icon, required this.text, required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }
}

class _TimeRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color, textMuted, textSecondary;

  const _TimeRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.textMuted,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 6),
      Text('$label: ',
          style: TextStyle(fontSize: 11, color: textMuted, fontWeight: FontWeight.w500)),
      Expanded(
        child: Text(value,
            style: TextStyle(fontSize: 11, color: textSecondary, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis),
      ),
    ]);
  }
}

// ════════════════════════════════════════════════
//  Booking Confirmation Dialog
// ════════════════════════════════════════════════

class _BookingDialog extends StatelessWidget {
  final String eventName;
  final num quantityKg;
  final Color primary, accent, green;

  const _BookingDialog({
    required this.eventName,
    required this.quantityKg,
    required this.primary,
    required this.accent,
    required this.green,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Icon
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: green.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.food_bank_rounded, color: green, size: 32),
          ),
          const SizedBox(height: 16),

          const Text(
            'Confirm Booking',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            'You are about to book',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 14),

          // Summary card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(children: [
              _SummaryRow(icon: Icons.person_rounded, label: 'Donor', value: eventName, color: primary),
              const SizedBox(height: 8),
              _SummaryRow(icon: Icons.scale_rounded, label: 'Quantity', value: '$quantityKg kg', color: accent),
            ]),
          ),
          const SizedBox(height: 20),

          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF64748B),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Book Now', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 8),
      Text('$label: ', style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
      Expanded(
        child: Text(value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
            overflow: TextOverflow.ellipsis),
      ),
    ]);
  }
}