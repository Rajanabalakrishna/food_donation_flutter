import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:food_donate/providers/ngo_provider.dart';
import 'cloth_donation_model.dart';
import 'cloth_donation_service.dart';

// ── Colors (match donor screen) ────────────────
const Color _primary = Color(0xFF1A1A2E);
const Color _accent = Color(0xFF6C63FF);
const Color _surface = Color(0xFFF8F7FF);
const Color _green = Color(0xFF10B981);
const Color _red = Color(0xFFEF4444);
const Color _orange = Color(0xFFF59E0B);
const Color _textPrimary = Color(0xFF1A1A2E);
const Color _textSecondary = Color(0xFF6B7280);
const Color _divider = Color(0xFFE5E7EB);

// ────────────────────────────────────────────────
//  NGO Cloth List Screen
// ────────────────────────────────────────────────
class NgoClothListScreen extends StatefulWidget {
  const NgoClothListScreen({super.key});

  @override
  State<NgoClothListScreen> createState() => _NgoClothListScreenState();
}

class _NgoClothListScreenState extends State<NgoClothListScreen>
    with SingleTickerProviderStateMixin {
  final _service = ClothDonationService();
  List<ClothDonation> _donations = [];
  bool _loading = true;
  String _filter = 'All';

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _loadDonations();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDonations() async {
    setState(() => _loading = true);
    try {
      final data = await _service.getAvailableCloth();
      setState(() => _donations = data);
      _fadeCtrl.forward(from: 0);
    } catch (e) {
      _showSnack('Failed to load: $e', isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  List<ClothDonation> get _filtered {
    if (_filter == 'All') return _donations;
    return _donations.where((d) =>
        d.clothItems.any((i) => i.clothType == _filter)
    ).toList();
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? _red : _green,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: RefreshIndicator(
        onRefresh: _loadDonations,
        color: _accent,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(child: _buildFilterChips()),
            if (_loading)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: _accent)))
            else if (_filtered.isEmpty)
              SliverFillRemaining(child: _buildEmpty())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: FadeTransition(
                  opacity: _fadeAnim,
                  child: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _ClothDonationCard(
                        donation: _filtered[i],
                        onTap: () => _openDetail(_filtered[i]),
                      ),
                      childCount: _filtered.length,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      backgroundColor: _primary,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          onPressed: _loadDonations,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cloth Donations',
              style: TextStyle(
                color: Colors.white, fontSize: 20,
                fontWeight: FontWeight.w800, letterSpacing: -0.5,
              ),
            ),
            Text(
              '${_donations.length} available',
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A1A2E), Color(0xFF6C63FF)],
            ),
          ),
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 20, top: 50),
              child: Icon(Icons.checkroom_rounded, size: 65, color: Colors.white.withOpacity(0.08)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final types = ['All', ...{
      for (final d in _donations)
        for (final i in d.clothItems) i.clothType
    }];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: types.map((t) {
          final selected = _filter == t;
          return GestureDetector(
            onTap: () => setState(() => _filter = t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? _accent : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? _accent : _divider),
                boxShadow: selected
                    ? [BoxShadow(color: _accent.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 3))]
                    : [],
              ),
              child: Text(
                t,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : _textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.checkroom_outlined, size: 72, color: _accent.withOpacity(0.3)),
          const SizedBox(height: 16),
          const Text('No cloth donations available', style: TextStyle(fontSize: 16, color: _textSecondary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Check back later or expand your radius', style: TextStyle(fontSize: 13, color: _textSecondary)),
        ],
      ),
    );
  }

  Future<void> _openDetail(ClothDonation donation) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NgoClothDetailScreen(donation: donation)),
    );
    if (result == true) _loadDonations();
  }
}

// ────────────────────────────────────────────────
//  Cloth Donation Card
// ────────────────────────────────────────────────
class _ClothDonationCard extends StatelessWidget {
  final ClothDonation donation;
  final VoidCallback onTap;

  const _ClothDonationCard({required this.donation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final allImages = donation.clothItems.expand((i) => i.images).toList();
    final typesSummary = donation.clothItems
        .map((i) => '${i.quantity}× ${i.clothType}')
        .take(3)
        .join(', ');
    final extra = donation.clothItems.length > 3 ? ' +${donation.clothItems.length - 3}' : '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image strip or placeholder
            if (allImages.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: SizedBox(
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: allImages.length,
                    itemBuilder: (ctx, i) => Image.network(
                      allImages[i],
                      width: 140, height: 140,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(width: 140, color: _surface, child: const Icon(Icons.broken_image_outlined, color: _textSecondary)),
                    ),
                  ),
                ),
              )
            else
              Container(
                height: 100,
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.06),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Center(child: Icon(Icons.checkroom_rounded, size: 48, color: _accent.withOpacity(0.3))),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          donation.ownerName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _textPrimary),
                        ),
                      ),
                      _StatusBadge(status: donation.bookingStatus),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$typesSummary$extra',
                    style: const TextStyle(fontSize: 13, color: _textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _InfoChip(icon: Icons.layers_rounded, label: '${donation.totalPieces} pieces', color: _accent),
                      const SizedBox(width: 8),
                      _InfoChip(icon: Icons.location_on_outlined, label: donation.address.split(',').first, color: _orange),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────
//  NGO Cloth Detail + Book Screen
// ────────────────────────────────────────────────
class NgoClothDetailScreen extends StatefulWidget {
  final ClothDonation donation;
  const NgoClothDetailScreen({super.key, required this.donation});

  @override
  State<NgoClothDetailScreen> createState() => _NgoClothDetailScreenState();
}

class _NgoClothDetailScreenState extends State<NgoClothDetailScreen> {
  final _service = ClothDonationService();
  bool _isBooking = false;

  ClothDonation get d => widget.donation;

  Future<void> _bookCloth() async {
    HapticFeedback.mediumImpact();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(color: _accent.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.checkroom_rounded, color: _accent, size: 30),
              ),
              const SizedBox(height: 16),
              const Text('Book this donation?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _textPrimary)),
              const SizedBox(height: 8),
              Text(
                '${d.totalPieces} clothing items from ${d.ownerName}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: _textSecondary),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: _divider),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: _textSecondary)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Confirm', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true) return;
    setState(() => _isBooking = true);

    try {
      final ngo = Provider.of<NgoProvider>(context, listen: false).ngo;
      final result = await _service.bookCloth(
        clothId: d.id,
        ngoId: ngo.id,
        ngoName: ngo.ngoName,
      );

      if (mounted) {
        HapticFeedback.heavyImpact();
        await _showResultDialog(result);
        Navigator.pop(context, result.won ? true : null);
      }
    } catch (e) {
      if (mounted) {
        HapticFeedback.vibrate();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: _red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _isBooking = false);
    }
  }

  Future<void> _showResultDialog(ClothBookingResult result) async {
    final won = result.won;
    final color = won ? _green : _red;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(
                  won ? Icons.emoji_events_rounded : Icons.close_rounded,
                  color: color, size: 36,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                won ? 'You Got It! 🏆' : 'Not This Time',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                result.message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: _textSecondary, height: 1.5),
              ),
              if (result.totalCompetitors > 1 && result.myScore != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _divider),
                  ),
                  child: Column(
                    children: [
                      _resultRow('ML Score', result.myScore!.toStringAsFixed(2), color),
                      const SizedBox(height: 6),
                      _resultRow('Competitors', '${result.totalCompetitors} NGOs', _textPrimary),
                      if (!won) ...[
                        const SizedBox(height: 6),
                        _resultRow('Allocated to', result.winnerName, _textPrimary),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity, height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color, elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    won ? 'Awesome!' : 'Got it',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value, Color valueColor) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, color: _textSecondary)),
      Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: valueColor)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final allImages = d.clothItems.expand((i) => i.images).toList();

    return Scaffold(
      backgroundColor: _surface,
      body: CustomScrollView(
        slivers: [
          // Image AppBar
          SliverAppBar(
            expandedHeight: allImages.isNotEmpty ? 280 : 160,
            pinned: true,
            backgroundColor: _primary,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.black26, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: allImages.isNotEmpty
                  ? PageView.builder(
                itemCount: allImages.length,
                itemBuilder: (ctx, i) => Image.network(
                  allImages[i], fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: _primary, child: const Icon(Icons.broken_image_outlined, color: Colors.white38)),
                ),
              )
                  : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1A1A2E), Color(0xFF6C63FF)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.checkroom_rounded, size: 80, color: Colors.white24),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Status
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.ownerName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _textPrimary)),
                            const SizedBox(height: 4),
                            Text(d.address, style: const TextStyle(fontSize: 13, color: _textSecondary)),
                          ],
                        ),
                      ),
                      _StatusBadge(status: d.bookingStatus),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Stats row
                  Row(
                    children: [
                      _StatCard(icon: Icons.layers_rounded, label: 'Total', value: '${d.totalPieces} pcs', color: _accent),
                      const SizedBox(width: 12),
                      _StatCard(icon: Icons.category_outlined, label: 'Types', value: '${d.clothItems.length}', color: _orange),
                      const SizedBox(width: 12),
                      _StatCard(icon: Icons.phone_outlined, label: 'Phone', value: d.phoneNumber, color: _green),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Cloth items
                  const Text('Clothing Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _textPrimary)),
                  const SizedBox(height: 12),
                  ...d.clothItems.asMap().entries.map(
                        (e) => _ClothItemDetailCard(index: e.key, item: e.value),
                  ),

                  if (d.description.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('Notes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _textPrimary)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _divider),
                      ),
                      child: Text(d.description, style: const TextStyle(fontSize: 14, color: _textSecondary, height: 1.5)),
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Book button
                  if (!d.isBooked)
                    Container(
                      width: double.infinity,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF6C63FF), Color(0xFF5B52E0)]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: _accent.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 8))],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _isBooking ? null : _bookCloth,
                          borderRadius: BorderRadius.circular(16),
                          child: Center(
                            child: _isBooking
                                ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)
                                : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.volunteer_activism_rounded, color: Colors.white, size: 22),
                                SizedBox(width: 10),
                                Text(
                                  'Book This Donation',
                                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _green.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: _green),
                          const SizedBox(width: 8),
                          Text(
                            'Booked by ${d.bookedByName}',
                            style: const TextStyle(color: _green, fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Cloth Item Detail Card ──
class _ClothItemDetailCard extends StatelessWidget {
  final int index;
  final ClothItem item;

  const _ClothItemDetailCard({required this.index, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(color: _accent.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Center(child: Text('${index + 1}', style: const TextStyle(color: _accent, fontSize: 12, fontWeight: FontWeight.w800))),
              ),
              const SizedBox(width: 10),
              Text('${item.quantity}× ${item.clothType}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _textPrimary)),
              const Spacer(),
              _conditionBadge(item.condition),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 6,
            children: [
              _tag(Icons.straighten_rounded, 'Size: ${item.size}'),
              _tag(Icons.wc_rounded, item.gender),
              _tag(Icons.schedule_rounded, item.ageYears),
            ],
          ),
          if (item.images.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 70,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: item.images.length,
                itemBuilder: (ctx, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.images[i],
                    width: 70, height: 70, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(width: 70, height: 70, color: _surface, child: const Icon(Icons.broken_image_outlined, color: _textSecondary)),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tag(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: _surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: _divider)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: _textSecondary),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: _textSecondary, fontWeight: FontWeight.w600)),
      ],
    ),
  );

  Widget _conditionBadge(String condition) {
    final colors = {'Like New': _green, 'Good': _accent, 'Fair': _orange, 'Worn': _red};
    final color = colors[condition] ?? _textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(condition, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
    );
  }
}

// ── Small Widgets ────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isAvailable = status == 'available';
    final color = isAvailable ? _green : _orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(
        isAvailable ? 'Available' : status.toUpperCase().replaceAll('_', ' '),
        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(label, style: const TextStyle(fontSize: 10, color: _textSecondary)),
          ],
        ),
      ),
    );
  }
}