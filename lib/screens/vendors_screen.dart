import 'package:flutter/material.dart';
import '../theme/app_styles.dart';
import '../models/vendor.dart';
import '../services/vendor_service.dart';

class VendorsScreen extends StatefulWidget {
  final String? initialCategory;

  const VendorsScreen({super.key, this.initialCategory});

  @override
  State<VendorsScreen> createState() => _VendorsScreenState();
}

class _VendorsScreenState extends State<VendorsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final VendorService _vendorService = VendorService();
  final TextEditingController _searchController = TextEditingController();
  List<Vendor> _searchResults = [];
  bool _isSearching = false;

  // Define vendor categories for tabs - ALL categories
  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'All',
      'category': null,
      'icon': Icons.apps,
    },
    {
      'name': 'Photographers',
      'category': VendorCategory.photographers,
      'icon': Icons.camera_alt,
    },
    {
      'name': 'Videographers',
      'category': VendorCategory.videographers,
      'icon': Icons.videocam,
    },
    {
      'name': 'DJ Services',
      'category': VendorCategory.dj,
      'icon': Icons.music_note,
    },
    {
      'name': 'Wedding',
      'category': VendorCategory.wedding,
      'icon': Icons.favorite,
    },
    {
      'name': 'Mehandi',
      'category': VendorCategory.mehandi,
      'icon': Icons.brush,
    },
    {
      'name': 'Musicians',
      'category': VendorCategory.musicians,
      'icon': Icons.piano,
    },
    {
      'name': 'Catering',
      'category': VendorCategory.catering,
      'icon': Icons.restaurant,
    },
    {
      'name': 'Decorators',
      'category': VendorCategory.decorators,
      'icon': Icons.design_services,
    },
    {
      'name': 'Florists',
      'category': VendorCategory.florists,
      'icon': Icons.local_florist,
    },
    {
      'name': 'Venues',
      'category': VendorCategory.venues,
      'icon': Icons.location_city,
    },
    {
      'name': 'Transportation',
      'category': VendorCategory.transportation,
      'icon': Icons.directions_car,
    },
    {
      'name': 'Security',
      'category': VendorCategory.security,
      'icon': Icons.security,
    },
    {
      'name': 'Entertainment',
      'category': VendorCategory.entertainment,
      'icon': Icons.theater_comedy,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _categories.length,
      vsync: this,
    );

    // Set initial tab based on the passed category
    if (widget.initialCategory != null) {
      final index = _categories.indexWhere(
        (cat) => cat['category'] == widget.initialCategory,
      );
      if (index != -1) {
        _tabController.index = index;
      }
    }

    _searchController.addListener(_onSearchChanged);

    // Debug: Print all vendors to help troubleshoot
    _vendorService.debugPrintAllVendors();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_searchController.text.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults.clear();
      });
    } else {
      setState(() {
        _isSearching = true;
      });
      _performSearch();
    }
  }

  void _performSearch() async {
    try {
      final results =
          await _vendorService.searchVendors(_searchController.text);
      if (mounted) {
        setState(() {
          _searchResults = results;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header with Search
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Find Vendors',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Bar
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search vendors...',
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.textSecondary,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Category Tabs
            if (!_isSearching)
              Container(
                color: AppColors.white,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  indicatorColor: AppColors.primary,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  labelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                  ),
                  tabs: _categories.map((category) {
                    return Tab(
                      icon: Icon(
                        category['icon'] as IconData,
                        size: 20,
                      ),
                      text: category['name'],
                    );
                  }).toList(),
                ),
              ),
            // Content
            Expanded(
              child: _isSearching
                  ? _buildSearchResults()
                  : TabBarView(
                      controller: _tabController,
                      children: _categories.map((category) {
                        return _buildCategoryView(category['category']);
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppColors.textSecondary,
            ),
            SizedBox(height: 16),
            Text(
              'No vendors found',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Try searching with different keywords',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: _buildVendorListCard(_searchResults[index]),
        );
      },
    );
  }

  Widget _buildCategoryView(String? category) {
    if (category == null) {
      // Show all vendors with sections
      return _buildAllVendorsView();
    }

    // Show specific category
    return FutureBuilder<List<Vendor>>(
      future: _vendorService.getVendorsByCategory(category),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Error loading ${VendorCategory.getDisplayName(category).toLowerCase()}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final vendors = snapshot.data ?? [];
        if (vendors.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _getCategoryIcon(category),
                  size: 64,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 16),
                Text(
                  'No ${VendorCategory.getDisplayName(category).toLowerCase()} found',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Looking for category: "$category"',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Check debug console for details',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Force refresh
                    _vendorService.clearCache();
                    setState(() {});
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Refresh Data'),
                ),
              ],
            ),
          );
        }

        return _buildVendorGrid(vendors);
      },
    );
  }

  Widget _buildAllVendorsView() {
    return FutureBuilder<Map<String, List<Vendor>>>(
      future: _vendorService.getAllVendorsGrouped(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Error loading vendors',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => setState(() {}),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final allVendorsByCategory = snapshot.data ?? {};

        if (allVendorsByCategory.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.store_outlined, color: Colors.grey, size: 64),
                SizedBox(height: 16),
                Text(
                  'No vendors available',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Please check back later',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Featured Vendors Section
              FutureBuilder<List<Vendor>>(
                future: _vendorService.getFeaturedVendors(limit: 5),
                builder: (context, featuredSnapshot) {
                  if (featuredSnapshot.hasData &&
                      featuredSnapshot.data!.isNotEmpty) {
                    return Column(
                      children: [
                        _buildCategorySection(
                            '⭐ Featured Vendors', featuredSnapshot.data!),
                        const SizedBox(height: 24),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              // Category Sections
              ...allVendorsByCategory.entries
                  .where((entry) => entry.value.isNotEmpty)
                  .map((entry) => Column(
                        children: [
                          _buildCategorySection(
                            '${_getCategoryEmoji(entry.key)} ${VendorCategory.getDisplayName(entry.key)}',
                            entry.value,
                          ),
                          const SizedBox(height: 24),
                        ],
                      )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategorySection(String title, List<Vendor> vendors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {
                // Get the category from the title and switch to that tab
                final category =
                    vendors.isNotEmpty ? vendors.first.category : null;
                if (category != null) {
                  final index = _categories.indexWhere(
                    (cat) => cat['category'] == category,
                  );
                  if (index != -1) {
                    _tabController.animateTo(index);
                  }
                }
              },
              child: const Text(
                'View All',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildHorizontalVendorList(vendors),
      ],
    );
  }

  Widget _buildHorizontalVendorList(List<Vendor> vendors) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: vendors.length,
        itemBuilder: (context, index) {
          return Container(
            width: 160,
            margin: const EdgeInsets.only(right: 12),
            child: _buildVendorCard(vendors[index]),
          );
        },
      ),
    );
  }

  Widget _buildVendorGrid(List<Vendor> vendors) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: vendors.length,
      itemBuilder: (context, index) {
        return _buildVendorCard(vendors[index]);
      },
    );
  }

  Widget _buildVendorCard(Vendor vendor) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vendor Image
          Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
              gradient: LinearGradient(
                colors: _getCategoryColors(vendor.category),
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // Category Icon
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      _getCategoryIcon(vendor.category),
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                // Verified badge
                if (vendor.isVerified)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.verified,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Vendor Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vendor.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    VendorCategory.getDisplayName(vendor.category),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 12,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          vendor.displayLocation,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < vendor.rating.floor()
                                ? Icons.star
                                : (index < vendor.rating
                                    ? Icons.star_half
                                    : Icons.star_border),
                            size: 12,
                            color: Colors.amber,
                          );
                        }),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${vendor.rating}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorListCard(Vendor vendor) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Vendor Image
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  colors: _getCategoryColors(vendor.category),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(
                _getCategoryIcon(vendor.category),
                color: AppColors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 12),
            // Vendor Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          vendor.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (vendor.isVerified)
                        const Icon(
                          Icons.verified,
                          size: 16,
                          color: Colors.green,
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    VendorCategory.getDisplayName(vendor.category),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 12,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          vendor.displayLocation,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < vendor.rating.floor()
                                ? Icons.star
                                : (index < vendor.rating
                                    ? Icons.star_half
                                    : Icons.star_border),
                            size: 12,
                            color: Colors.amber,
                          );
                        }),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${vendor.rating} (${vendor.reviewCount})',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        vendor.priceRange,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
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

  List<Color> _getCategoryColors(String category) {
    switch (category) {
      case VendorCategory.videographers:
        return [Colors.purple.shade200, Colors.purple.shade100];
      case VendorCategory.photographers:
        return [Colors.blue.shade200, Colors.blue.shade100];
      case VendorCategory.dj:
        return [Colors.orange.shade200, Colors.orange.shade100];
      case VendorCategory.wedding:
        return [Colors.pink.shade200, Colors.pink.shade100];
      case VendorCategory.mehandi:
        return [Colors.green.shade200, Colors.green.shade100];
      case VendorCategory.musicians:
        return [Colors.teal.shade200, Colors.teal.shade100];
      case VendorCategory.catering:
        return [Colors.red.shade200, Colors.red.shade100];
      case VendorCategory.decorators:
        return [Colors.indigo.shade200, Colors.indigo.shade100];
      case VendorCategory.florists:
        return [Colors.lightGreen.shade200, Colors.lightGreen.shade100];
      case VendorCategory.venues:
        return [Colors.brown.shade200, Colors.brown.shade100];
      case VendorCategory.transportation:
        return [Colors.cyan.shade200, Colors.cyan.shade100];
      case VendorCategory.security:
        return [Colors.blueGrey.shade200, Colors.blueGrey.shade100];
      case VendorCategory.entertainment:
        return [Colors.deepPurple.shade200, Colors.deepPurple.shade100];
      default:
        return [Colors.grey.shade200, Colors.grey.shade100];
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case VendorCategory.photographers:
        return Icons.camera_alt;
      case VendorCategory.videographers:
        return Icons.videocam;
      case VendorCategory.dj:
        return Icons.music_note;
      case VendorCategory.wedding:
        return Icons.favorite;
      case VendorCategory.mehandi:
        return Icons.brush;
      case VendorCategory.musicians:
        return Icons.piano;
      case VendorCategory.catering:
        return Icons.restaurant;
      case VendorCategory.decorators:
        return Icons.design_services;
      case VendorCategory.florists:
        return Icons.local_florist;
      case VendorCategory.venues:
        return Icons.location_city;
      case VendorCategory.transportation:
        return Icons.directions_car;
      case VendorCategory.security:
        return Icons.security;
      case VendorCategory.entertainment:
        return Icons.theater_comedy;
      default:
        return Icons.business;
    }
  }

  String _getCategoryEmoji(String category) {
    switch (category) {
      case VendorCategory.photographers:
        return '📸';
      case VendorCategory.videographers:
        return '🎥';
      case VendorCategory.dj:
        return '🎵';
      case VendorCategory.wedding:
        return '💒';
      case VendorCategory.mehandi:
        return '🎨';
      case VendorCategory.musicians:
        return '🎼';
      case VendorCategory.catering:
        return '🍽️';
      case VendorCategory.decorators:
        return '🎪';
      case VendorCategory.florists:
        return '🌸';
      case VendorCategory.venues:
        return '🏛️';
      case VendorCategory.transportation:
        return '🚗';
      case VendorCategory.security:
        return '🛡️';
      case VendorCategory.entertainment:
        return '🎭';
      default:
        return '📋';
    }
  }
}
