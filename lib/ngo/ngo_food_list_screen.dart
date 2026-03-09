import 'package:flutter/material.dart';
import 'package:food_donate/providers/ngo_provider.dart';
import 'package:provider/provider.dart';

import '../apptheme.dart';
import 'ngo_food_detail_screen.dart';
import 'ngo_food_model.dart';
import 'ngo_food_service.dart';

class NgoFoodListScreen extends StatefulWidget {
  static const String routeName = '/ngo-food-list';
  const NgoFoodListScreen({super.key});

  @override
  State<NgoFoodListScreen> createState() =>
      _NgoFoodListScreenState();
}

class _NgoFoodListScreenState extends State<NgoFoodListScreen>
    with SingleTickerProviderStateMixin {
  final NgoFoodService _service = NgoFoodService();

  List<NearbyFoodDonation> _donations = [];
  bool _isLoading = true;
  String? _error;
  bool _migrationDone = false;

  int _selectedRadiusIndex = 0;
  final List<String> _radiusLabels = [
    'All',
    '10 km',
    '25 km',
    '50 km',
    '100 km',
  ];
  final List<double?> _radiusValues = [null, 10, 25, 50, 100];

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _initAndLoad();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _initAndLoad() async {
    if (!_migrationDone) {
      try {
        debugPrint('🔄 Running one-time GeoJSON migration...');
        final result = await _service.runMigration();
        debugPrint('✅ Migration result: $result');
        _migrationDone = true;
      } catch (e) {
        debugPrint('⚠️ Migration error (non-fatal): $e');
      }
    }

    final ngo =
        Provider.of<NgoProvider>(context, listen: false).ngo;
    debugPrint('═══════════════════════════════════');
    debugPrint('NGO Name: ${ngo.ngoName}');
    debugPrint('NGO Latitude: ${ngo.latitude}');
    debugPrint('NGO Longitude: ${ngo.longitude}');
    debugPrint('═══════════════════════════════════');

    await _loadFood();
  }

  Future<void> _loadFood() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      List<NearbyFoodDonation> result;

      if (_selectedRadiusIndex == 0) {
        result = await _service.getAvailableFood();
      } else {
        final ngo =
            Provider.of<NgoProvider>(context, listen: false)
                .ngo;
        final lat = ngo.latitude;
        final lng = ngo.longitude;

        debugPrint(
            '📍 Using NGO location: lat=$lat, lng=$lng');
        debugPrint(
            '📍 Radius: ${_radiusValues[_selectedRadiusIndex]} km');

        if (lat == 0 && lng == 0) {
          setState(() {
            _error =
            "Your NGO location is not set (lat=0, lng=0).\n\nPlease update your NGO profile with valid coordinates.";
            _isLoading = false;
          });
          return;
        }

        result = await _service.getNearbyFood(
          lat: lat,
          lng: lng,
          radiusKm: _radiusValues[_selectedRadiusIndex]!,
        );
      }

      setState(() {
        _donations = result;
        _isLoading = false;
      });
      _animController.reset();
      _animController.forward();
    } catch (e) {
      debugPrint('❌ Load food error: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Column(
        children: [
          _buildHeader(context),
          _buildFilterBar(),
          if (!_isLoading && _error == null)
            _buildResultsCount(),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: _buildBody(),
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
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 20),
          child: Row(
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
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Available Food",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Browse nearby food donations",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              // Debug button
              GestureDetector(
                onTap: () => _showDebugDialog(),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bug_report_rounded,
                    color: Colors.white70,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  FILTER BAR
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color:
                  AppTheme.accentColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.filter_list_rounded,
                  size: 14,
                  color: AppTheme.accentColor,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                "Filter by distance",
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Builder(builder: (context) {
                final ngo =
                    Provider.of<NgoProvider>(
                        context,
                        listen: false)
                        .ngo;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor
                        .withOpacity(0.06),
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.my_location_rounded,
                        size: 10,
                        color: AppTheme.accentColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${ngo.latitude.toStringAsFixed(3)}, ${ngo.longitude.toStringAsFixed(3)}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.accentColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(
                _radiusLabels.length,
                    (i) {
                  final isSelected =
                      _selectedRadiusIndex == i;
                  return Padding(
                    padding:
                    const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        setState(() =>
                        _selectedRadiusIndex = i);
                        _loadFood();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(
                            milliseconds: 200),
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.accentColor
                              : AppTheme.inputFill,
                          borderRadius:
                          BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.accentColor
                                : AppTheme.borderColor,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          _radiusLabels[i],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  RESULTS COUNT
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildResultsCount() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color:
              AppTheme.successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              size: 14,
              color: AppTheme.successColor,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_donations.length} donation${_donations.length == 1 ? '' : 's'} found',
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (_selectedRadiusIndex > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color:
                AppTheme.accentColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'within ${_radiusLabels[_selectedRadiusIndex]}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  BODY SWITCHER
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_error != null) {
      return _buildErrorState();
    }

    if (_donations.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadFood,
      color: AppTheme.accentColor,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        itemCount: _donations.length,
        separatorBuilder: (_, __) =>
        const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            _FoodDonationCard(
              donation: _donations[index],
              onTap: () async {
                final booked = await Navigator.pushNamed(
                  context,
                  NgoFoodDetailScreen.routeName,
                  arguments: _donations[index],
                );
                if (booked == true) _loadFood();
              },
            ),
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  LOADING STATE
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              color: AppTheme.accentColor,
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Finding food donations...",
            style: TextStyle(
              color: AppTheme.textSecondary.withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ERROR STATE
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color:
                AppTheme.errorColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppTheme.errorColor,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Something went wrong",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 180,
              height: 44,
              child: ElevatedButton(
                onPressed: _loadFood,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh_rounded,
                        size: 18),
                    SizedBox(width: 6),
                    Text(
                      "Retry",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 180,
              height: 44,
              child: OutlinedButton(
                onPressed: () async {
                  try {
                    AppTheme.showSnackBar(
                      context,
                      'Running migration...',
                    );
                    final result =
                    await _service.runMigration();
                    if (mounted) {
                      AppTheme.showSnackBar(
                        context,
                        result,
                      );
                      _loadFood();
                    }
                  } catch (e) {
                    if (mounted) {
                      AppTheme.showSnackBar(
                        context,
                        'Error: $e',
                        isError: true,
                      );
                    }
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                  AppTheme.textSecondary,
                  side: const BorderSide(
                    color: AppTheme.borderColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Icon(Icons.build_rounded,
                        size: 16),
                    SizedBox(width: 6),
                    Text(
                      "Fix & Retry",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  EMPTY STATE
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.warningColor
                    .withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.no_food_rounded,
                size: 44,
                color: AppTheme.warningColor,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "No food available",
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _selectedRadiusIndex > 0
                  ? 'Try increasing the radius'
                  : 'Check back later!',
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 42,
              child: ElevatedButton(
                onPressed: _loadFood,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded,
                        size: 18),
                    SizedBox(width: 6),
                    Text(
                      "Refresh",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  DEBUG DIALOG
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  void _showDebugDialog() async {
    try {
      final debugData = await _service.debugGeo();
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                AppTheme.radiusLg,
              ),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.warningColor
                        .withOpacity(0.1),
                    borderRadius:
                    BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.bug_report_rounded,
                    color: AppTheme.warningColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Debug Info',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Text(
                'Total docs: ${debugData['totalDocs']}\n'
                    'Docs with valid GeoJSON: ${debugData['docsWithPoint']}\n\n'
                    'Indexes: ${debugData['indexes']?.toString() ?? 'none'}\n\n'
                    'Documents:\n${debugData['documents']?.map((d) => '${d['name']}: point=${d['pointCoords']}').join('\n') ?? 'none'}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(ctx),
                child: const Text('Close'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    final result =
                    await _service.runMigration();
                    if (mounted) {
                      AppTheme.showSnackBar(
                        context,
                        result,
                      );
                      _loadFood();
                    }
                  } catch (e) {
                    if (mounted) {
                      AppTheme.showSnackBar(
                        context,
                        'Migration error: $e',
                        isError: true,
                      );
                    }
                  }
                },
                child: const Text('Run Migration'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        AppTheme.showSnackBar(
          context,
          'Debug error: $e',
          isError: true,
        );
      }
    }
  }
}

// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
//  FOOD DONATION CARD
// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
class _FoodDonationCard extends StatelessWidget {
  final NearbyFoodDonation donation;
  final VoidCallback onTap;

  const _FoodDonationCard({
    required this.donation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = donation.displayImage.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
            // ── Image ──
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft:
                Radius.circular(AppTheme.radiusLg),
                bottomLeft:
                Radius.circular(AppTheme.radiusLg),
              ),
              child: hasImage
                  ? Image.network(
                donation.displayImage,
                width: 110,
                height: 125,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _imagePlaceholder(),
              )
                  : _imagePlaceholder(),
            ),

            // ── Content ──
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    // ── Name + Time ──
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            donation.eventManagerName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color:
                              AppTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.textSecondary
                                .withOpacity(0.06),
                            borderRadius:
                            BorderRadius.circular(6),
                          ),
                          child: Text(
                            donation.timeAgo,
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme
                                  .textSecondary
                                  .withOpacity(0.7),
                              fontWeight:
                              FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // ── Food Items ──
                    _infoRow(
                      Icons.restaurant_rounded,
                      donation.foodItemsSummary,
                      AppTheme.textSecondary,
                    ),

                    const SizedBox(height: 6),

                    // ── Quantity + Distance ──
                    Row(
                      children: [
                        _infoRow(
                          Icons.scale_rounded,
                          '${donation.totalQuantityKg} kg',
                          AppTheme.textSecondary,
                          bold: true,
                        ),
                        if (donation
                            .distanceText.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          Container(
                            padding:
                            const EdgeInsets
                                .symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme
                                  .successColor
                                  .withOpacity(0.08),
                              borderRadius:
                              BorderRadius.circular(
                                  10),
                              border: Border.all(
                                color: AppTheme
                                    .successColor
                                    .withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              mainAxisSize:
                              MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons
                                      .location_on_rounded,
                                  size: 12,
                                  color: AppTheme
                                      .successColor,
                                ),
                                const SizedBox(
                                    width: 3),
                                Text(
                                  donation.distanceText,
                                  style:
                                  const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme
                                        .successColor,
                                    fontWeight:
                                    FontWeight
                                        .w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 6),

                    // ── Address ──
                    _infoRow(
                      Icons.place_rounded,
                      donation.address,
                      AppTheme.textSecondary
                          .withOpacity(0.6),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
      IconData icon,
      String text,
      Color color, {
        bool bold = false,
      }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight:
              bold ? FontWeight.w600 : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 110,
      height: 125,
      decoration: BoxDecoration(
        color: AppTheme.accentColor.withOpacity(0.06),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fastfood_rounded,
            size: 32,
            color: AppTheme.accentColor.withOpacity(0.3),
          ),
          const SizedBox(height: 4),
          Text(
            "No image",
            style: TextStyle(
              fontSize: 10,
              color:
              AppTheme.textSecondary.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }
}