import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:food_donate/providers/user_provider.dart';

import 'cloth_donation_model.dart';
import 'cloth_donation_service.dart';

// ── Enums / Constants ──────────────────────────
const List<String> kClothTypes = [
  'Shirt', 'Pant', 'Saree', 'Dress',
  'Jacket', 'Sweater', 'Kids Wear', 'Kurta', 'Shorts', 'Other'
];
const List<String> kSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL', 'Kids', 'Free Size'];
const List<String> kAgeYears = [
  'Less than 1 year', '1-2 years', '2-3 years', '3-5 years', '5+ years'
];
const List<String> kConditions = ['Like New', 'Good', 'Fair', 'Worn'];
const List<String> kGenders = ['Men', 'Women', 'Kids', 'Unisex'];

// ── Colors ─────────────────────────────────────
const Color _primary = Color(0xFF1A1A2E);
const Color _accent = Color(0xFF6C63FF);
const Color _surface = Color(0xFFF8F7FF);
const Color _card = Colors.white;
const Color _textPrimary = Color(0xFF1A1A2E);
const Color _textSecondary = Color(0xFF6B7280);
const Color _green = Color(0xFF10B981);
const Color _red = Color(0xFFEF4444);
const Color _divider = Color(0xFFE5E7EB);

class ClothDonateScreen extends StatefulWidget {
  const ClothDonateScreen({super.key});

  @override
  State<ClothDonateScreen> createState() => _ClothDonateScreenState();
}

class _ClothDonateScreenState extends State<ClothDonateScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _service = ClothDonationService();
  final _picker = ImagePicker();

  // Controllers
  final _ownerCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _altPhoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  // Location
  double _lat = 0, _lng = 0;
  bool _fetchingLocation = false;

  // Cloth items
  final List<_ClothItemEntry> _items = [];

  // Loading
  bool _isSubmitting = false;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
    _addItem(); // start with one item
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _ownerCtrl.dispose();
    _phoneCtrl.dispose();
    _altPhoneCtrl.dispose();
    _addressCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _addItem() {
    setState(() => _items.add(_ClothItemEntry()));
  }

  void _removeItem(int idx) {
    if (_items.length == 1) return;
    setState(() => _items.removeAt(idx));
  }

  Future<void> _fetchLocation() async {
    setState(() => _fetchingLocation = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        throw Exception("Location permission denied");
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      final place = placemarks.first;
      final addr =
          '${place.street ?? ''}, ${place.locality ?? ''}, ${place.administrativeArea ?? ''}, ${place.country ?? ''}';
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _addressCtrl.text = addr;
      });
      HapticFeedback.lightImpact();
    } catch (e) {
      _showSnack('Could not get location: $e', isError: true);
    } finally {
      setState(() => _fetchingLocation = false);
    }
  }

  Future<void> _pickImages(int itemIdx) async {
    final picked = await _picker.pickMultiImage(imageQuality: 70);
    if (picked.isEmpty) return;
    setState(() => _items[itemIdx].imageFiles.addAll(picked.map((e) => File(e.path))));
  }

  void _removeImage(int itemIdx, int imgIdx) {
    setState(() => _items[itemIdx].imageFiles.removeAt(imgIdx));
  }

  Future<List<String>> _uploadImages(List<File> files, String userId) async {
    final urls = <String>[];
    for (int i = 0; i < files.length; i++) {
      final ref = FirebaseStorage.instance
          .ref('cloth_donations/$userId/${DateTime.now().millisecondsSinceEpoch}_$i.jpg');
      await ref.putFile(files[i]);
      urls.add(await ref.getDownloadURL());
    }
    return urls;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_lat == 0 || _lng == 0) {
      _showSnack('Please fetch your location first', isError: true);
      return;
    }
    if (_items.isEmpty) {
      _showSnack('Add at least one clothing item', isError: true);
      return;
    }
    for (int i = 0; i < _items.length; i++) {
      if (!_items[i].isValid) {
        _showSnack('Please fill all fields for item ${i + 1}', isError: true);
        return;
      }
    }

    setState(() => _isSubmitting = true);
    HapticFeedback.mediumImpact();

    try {
      final userId = Provider.of<UserProvider>(context, listen: false).user.id;

      // Build cloth items with uploaded image URLs
      final clothItemsList = <ClothItem>[];
      for (final entry in _items) {
        final urls = entry.imageFiles.isNotEmpty
            ? await _uploadImages(entry.imageFiles, userId)
            : <String>[];
        clothItemsList.add(ClothItem(
          clothType: entry.clothType!,
          size: entry.size!,
          ageYears: entry.ageYears!,
          condition: entry.condition!,
          quantity: entry.quantity,
          gender: entry.gender!,
          images: urls,
        ));
      }

      final donation = ClothDonation(
        id: '',
        userId: userId,
        ownerName: _ownerCtrl.text.trim(),
        phoneNumber: _phoneCtrl.text.trim(),
        alternativePhoneNumber: _altPhoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        latitude: _lat,
        longitude: _lng,
        clothItems: clothItemsList,
        totalPieces: clothItemsList.fold(0, (s, e) => s + e.quantity),
        description: _descCtrl.text.trim(),
        createdAt: DateTime.now(),
      );

      await _service.donateCloth(
        context: context,
        donation: donation,
        onSuccess: () {},
      );

      if (mounted) {
        HapticFeedback.heavyImpact();
        await _showSuccessDialog();
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) _showSnack('Failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _showSuccessDialog() async {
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
                  color: _green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.checkroom_rounded, color: _green, size: 40),
              ),
              const SizedBox(height: 20),
              const Text(
                'Donation Submitted!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Nearby NGOs have been notified.\nThank you for your kindness! 💜',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: _textSecondary, height: 1.5),
              ),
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
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: Form(
                key: _formKey,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      _sectionHeader('👤 Donor Details'),
                      const SizedBox(height: 16),
                      _buildDonorSection(),
                      const SizedBox(height: 28),
                      _sectionHeader('📍 Pickup Location'),
                      const SizedBox(height: 16),
                      _buildLocationSection(),
                      const SizedBox(height: 28),
                      _sectionHeader('👕 Clothing Items'),
                      const SizedBox(height: 16),
                      ..._items.asMap().entries.map(
                            (e) => _ClothItemCard(
                          key: ValueKey(e.key),
                          index: e.key,
                          entry: e.value,
                          canRemove: _items.length > 1,
                          onRemove: () => _removeItem(e.key),
                          onPickImages: () => _pickImages(e.key),
                          onRemoveImage: (imgIdx) => _removeImage(e.key, imgIdx),
                          onChanged: () => setState(() {}),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildAddItemButton(),
                      const SizedBox(height: 28),
                      _sectionHeader('📝 Additional Notes'),
                      const SizedBox(height: 16),
                      _buildDescriptionField(),
                      const SizedBox(height: 32),
                      _buildSubmitButton(),
                      const SizedBox(height: 40),
                    ],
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
      expandedHeight: 140,
      pinned: true,
      backgroundColor: _primary,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cloth Donation',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              'Give your clothes a second life',
              style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w400),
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
              padding: const EdgeInsets.only(right: 20, top: 60),
              child: Icon(Icons.checkroom_rounded, size: 70, color: Colors.white.withOpacity(0.08)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) => Text(
    title,
    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _textPrimary),
  );

  Widget _buildDonorSection() {
    return Column(
      children: [
        _inputCard(
          child: Column(
            children: [
              _textField(
                controller: _ownerCtrl,
                label: 'Your Full Name',
                icon: Icons.person_outline_rounded,
                validator: (v) => v!.isEmpty ? 'Name is required' : null,
              ),
              _dividerLine(),
              _textField(
                controller: _phoneCtrl,
                label: 'Phone Number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) => v!.length < 10 ? 'Enter valid phone' : null,
              ),
              _dividerLine(),
              _textField(
                controller: _altPhoneCtrl,
                label: 'Alternative Phone (Optional)',
                icon: Icons.phone_callback_outlined,
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    return Column(
      children: [
        _inputCard(
          child: Column(
            children: [
              _textField(
                controller: _addressCtrl,
                label: 'Pickup Address',
                icon: Icons.location_on_outlined,
                maxLines: 2,
                validator: (v) => v!.isEmpty ? 'Address is required' : null,
              ),
              if (_lat != 0) ...[
                _dividerLine(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, color: _green, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              'GPS: ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}',
                              style: const TextStyle(
                                color: _green, fontSize: 12, fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _fetchingLocation ? null : _fetchLocation,
            icon: _fetchingLocation
                ? const SizedBox(
              width: 16, height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: _accent),
            )
                : const Icon(Icons.my_location_rounded, size: 18, color: _accent),
            label: Text(
              _fetchingLocation ? 'Fetching...' : 'Use My Current Location',
              style: const TextStyle(color: _accent, fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _accent),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddItemButton() {
    return GestureDetector(
      onTap: _addItem,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          border: Border.all(color: _accent, width: 1.5),
          borderRadius: BorderRadius.circular(14),
          color: _accent.withOpacity(0.04),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline_rounded, color: _accent, size: 20),
            const SizedBox(width: 8),
            Text(
              'Add Another Clothing Item',
              style: TextStyle(
                color: _accent, fontWeight: FontWeight.w700, fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return _inputCard(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: TextFormField(
          controller: _descCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Any special notes about the clothes (optional)',
            hintStyle: const TextStyle(color: _textSecondary, fontSize: 14),
            contentPadding: const EdgeInsets.all(16),
            border: InputBorder.none,
            prefixIcon: const Padding(
              padding: EdgeInsets.only(left: 16, right: 12, top: 12),
              child: Icon(Icons.notes_rounded, color: _textSecondary, size: 20),
            ),
            prefixIconConstraints: const BoxConstraints(),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    final totalPieces = _items.fold<int>(0, (sum, e) => sum + e.quantity);

    return Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF5B52E0)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isSubmitting ? null : _submit,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: _isSubmitting
                ? const SizedBox(
              width: 24, height: 24,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.volunteer_activism_rounded, color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Text(
                  'Donate $totalPieces Piece${totalPieces == 1 ? '' : 's'}',
                  style: const TextStyle(
                    color: Colors.white, fontSize: 17,
                    fontWeight: FontWeight.w800, letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Reusable widgets ────────────────────────
  Widget _inputCard({required Widget child}) => Container(
    decoration: BoxDecoration(
      color: _card,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4)),
      ],
    ),
    child: child,
  );

  Widget _dividerLine() => const Divider(height: 1, thickness: 1, color: _divider, indent: 16, endIndent: 16);

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(color: _textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: _textSecondary, fontSize: 14),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: InputBorder.none,
          prefixIcon: Icon(icon, color: _textSecondary, size: 20),
        ),
      );
}

// ════════════════════════════════════════════════
//  Cloth Item Entry (state holder)
// ════════════════════════════════════════════════
class _ClothItemEntry {
  String? clothType;
  String? size;
  String? ageYears;
  String? condition;
  String? gender;
  int quantity = 1;
  List<File> imageFiles = [];

  bool get isValid =>
      clothType != null &&
          size != null &&
          ageYears != null &&
          condition != null &&
          gender != null;
}

// ════════════════════════════════════════════════
//  Cloth Item Card Widget
// ════════════════════════════════════════════════
class _ClothItemCard extends StatefulWidget {
  final int index;
  final _ClothItemEntry entry;
  final bool canRemove;
  final VoidCallback onRemove;
  final VoidCallback onPickImages;
  final void Function(int) onRemoveImage;
  final VoidCallback onChanged;

  const _ClothItemCard({
    super.key,
    required this.index,
    required this.entry,
    required this.canRemove,
    required this.onRemove,
    required this.onPickImages,
    required this.onRemoveImage,
    required this.onChanged,
  });

  @override
  State<_ClothItemCard> createState() => _ClothItemCardState();
}

class _ClothItemCardState extends State<_ClothItemCard> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _accent.withOpacity(0.06),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(color: _accent, borderRadius: BorderRadius.circular(8)),
                  child: Center(
                    child: Text(
                      '${widget.index + 1}',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Clothing Item',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _textPrimary),
                ),
                const Spacer(),
                if (widget.canRemove)
                  GestureDetector(
                    onTap: widget.onRemove,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.close_rounded, size: 16, color: _red),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Row 1: Type + Gender
                Row(
                  children: [
                    Expanded(child: _buildDropdown('Cloth Type', kClothTypes, widget.entry.clothType, (v) {
                      setState(() { widget.entry.clothType = v; widget.onChanged(); });
                    })),
                    const SizedBox(width: 12),
                    Expanded(child: _buildDropdown('Gender', kGenders, widget.entry.gender, (v) {
                      setState(() { widget.entry.gender = v; widget.onChanged(); });
                    })),
                  ],
                ),
                const SizedBox(height: 12),

                // Row 2: Size + Condition
                Row(
                  children: [
                    Expanded(child: _buildDropdown('Size', kSizes, widget.entry.size, (v) {
                      setState(() { widget.entry.size = v; widget.onChanged(); });
                    })),
                    const SizedBox(width: 12),
                    Expanded(child: _buildDropdown('Condition', kConditions, widget.entry.condition, (v) {
                      setState(() { widget.entry.condition = v; widget.onChanged(); });
                    })),
                  ],
                ),
                const SizedBox(height: 12),

                // Row 3: Age + Quantity
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _buildDropdown('How old is it?', kAgeYears, widget.entry.ageYears, (v) {
                        setState(() { widget.entry.ageYears = v; widget.onChanged(); });
                      }),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _buildQuantityPicker(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Images
                _buildImageSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String hint, List<String> items, String? value, void Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: _divider),
        borderRadius: BorderRadius.circular(12),
        color: _surface,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint, style: const TextStyle(color: _textSecondary, fontSize: 12)),
          isExpanded: true,
          icon: const Icon(Icons.expand_more_rounded, size: 18, color: _textSecondary),
          style: const TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildQuantityPicker() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _divider),
        borderRadius: BorderRadius.circular(12),
        color: _surface,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _qBtn(Icons.remove, () {
            if (widget.entry.quantity > 1) {
              setState(() { widget.entry.quantity--; widget.onChanged(); });
            }
          }),
          Text(
            '${widget.entry.quantity}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _textPrimary),
          ),
          _qBtn(Icons.add, () {
            setState(() { widget.entry.quantity++; widget.onChanged(); });
          }),
        ],
      ),
    );
  }

  Widget _qBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(10),
      child: Icon(icon, size: 16, color: _accent),
    ),
  );

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.photo_library_outlined, size: 16, color: _textSecondary),
            const SizedBox(width: 6),
            const Text('Photos', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _textPrimary)),
            const Spacer(),
            GestureDetector(
              onTap: widget.onPickImages,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add_photo_alternate_outlined, size: 14, color: _accent),
                    const SizedBox(width: 4),
                    const Text('Add', style: TextStyle(fontSize: 12, color: _accent, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (widget.entry.imageFiles.isNotEmpty) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.entry.imageFiles.length,
              itemBuilder: (ctx, i) => Stack(
                children: [
                  Container(
                    width: 80, height: 80,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      image: DecorationImage(
                        image: FileImage(widget.entry.imageFiles[i]),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 3, right: 11,
                    child: GestureDetector(
                      onTap: () => widget.onRemoveImage(i),
                      child: Container(
                        width: 20, height: 20,
                        decoration: const BoxDecoration(color: _red, shape: BoxShape.circle),
                        child: const Icon(Icons.close, size: 12, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          const SizedBox(height: 8),
          GestureDetector(
            onTap: widget.onPickImages,
            child: Container(
              width: double.infinity,
              height: 64,
              decoration: BoxDecoration(
                border: Border.all(color: _divider, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(12),
                color: _surface,
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, color: _textSecondary, size: 22),
                  SizedBox(height: 4),
                  Text('Tap to add photos', style: TextStyle(color: _textSecondary, fontSize: 11)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}