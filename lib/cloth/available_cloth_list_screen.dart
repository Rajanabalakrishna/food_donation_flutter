import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:food_donate/providers/ngo_provider.dart';
import 'cloth_donation_model.dart';
import 'cloth_donation_service.dart';

const Color _primary = Color(0xFF1A1A2E);
const Color _accent = Color(0xFF6C63FF);
const Color _surface = Color(0xFFF8F7FF);
const Color _card = Colors.white;
const Color _textPrimary = Color(0xFF1A1A2E);
const Color _textSecondary = Color(0xFF6B7280);
const Color _green = Color(0xFF10B981);
const Color _red = Color(0xFFEF4444);
const Color _divider = Color(0xFFE5E7EB);

class AvailableClothListScreen extends StatefulWidget {
  static const String routeName = '/ngo-cloth-list';
  const AvailableClothListScreen({super.key});

  @override
  State<AvailableClothListScreen> createState() => _AvailableClothListScreenState();
}

class _AvailableClothListScreenState extends State<AvailableClothListScreen> {
  final _service = ClothDonationService();
  List<ClothDonation> _donations = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchClothDonations();
  }

  Future<void> _fetchClothDonations() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final donations = await _service.getAvailableCloth();
      setState(() {
        _donations = donations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _bookCloth(ClothDonation donation) async {
    final ngo = Provider.of<NgoProvider>(context, listen: false).ngo;
    if (ngo == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Confirm Booking', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          'Book ${donation.totalPieces} clothing items from ${donation.ownerName}?',
          style: const TextStyle(fontSize: 14, color: _textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: _textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Book Now', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      HapticFeedback.mediumImpact();
      final result = await _service.bookCloth(
        clothId: donation.id,
        ngoId: ngo.id,
        ngoName: ngo.ngoName,
      );

      if (mounted) {
        HapticFeedback.heavyImpact();
        await _showResultDialog(result);
        _fetchClothDonations(); // refresh list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$e'),
            backgroundColor: _red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> _showResultDialog(ClothBookingResult result) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: (result.won ? _green : _red).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  result.won ? Icons.celebration_rounded : Icons.info_outline_rounded,
                  color: result.won ? _green : _red,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                result.won ? 'Booking Successful!' : 'Not Selected',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                result.message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: _textSecondary, height: 1.5),
              ),
              if (result.myScore != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Your Score: ${result.myScore?.toStringAsFixed(2)} • Competitors: ${result.totalCompetitors}',
                    style: const TextStyle(fontSize: 12, color: _accent, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('Done', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: _accent)),
            )
          else if (_error != null)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded, size: 60, color: _red.withOpacity(0.5)),
                    const SizedBox(height: 16),
                    Text('Failed to load', style: TextStyle(fontSize: 16, color: _textSecondary)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _fetchClothDonations,
                      style: ElevatedButton.styleFrom(backgroundColor: _accent),
                      child: const Text('Retry', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            )
          else if (_donations.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.checkroom_rounded, size: 70, color: _accent.withOpacity(0.3)),
                      const SizedBox(height: 16),
                      const Text('No Clothes Available', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _textPrimary)),
                      const SizedBox(height: 6),
                      const Text('Check back later for new donations', style: TextStyle(fontSize: 14, color: _textSecondary)),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildDonationCard(_donations[index]),
                    childCount: _donations.length,
                  ),
                ),
              ),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: _primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          onPressed: _fetchClothDonations,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Available Clothes',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
            Text(
              '${_donations.length} donation${_donations.length == 1 ? '' : 's'} available',
              style: const TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w400),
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
        ),
      ),
    );
  }

  Widget _buildDonationCard(ClothDonation donation) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _accent.withOpacity(0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.checkroom_rounded, color: _accent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        donation.ownerName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        donation.address,
                        style: const TextStyle(fontSize: 12, color: _textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${donation.totalPieces} pcs',
                    style: const TextStyle(color: _green, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),

          // Cloth items
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: donation.clothItems.map((item) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _divider),
                  ),
                  child: Text(
                    '${item.quantity}x ${item.clothType} (${item.size})',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _textPrimary),
                  ),
                );
              }).toList(),
            ),
          ),

          // Info row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                _infoChip(Icons.phone_outlined, donation.phoneNumber),
                const SizedBox(width: 8),
                if (donation.clothItems.isNotEmpty)
                  _infoChip(Icons.star_outline_rounded, donation.clothItems.first.condition),
              ],
            ),
          ),

          if (donation.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Text(
                donation.description,
                style: const TextStyle(fontSize: 12, color: _textSecondary, height: 1.4),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),

          // Book button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _bookCloth(donation),
                icon: const Icon(Icons.volunteer_activism_rounded, size: 18, color: Colors.white),
                label: const Text(
                  'Book This Donation',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: _textSecondary),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 11, color: _textSecondary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
