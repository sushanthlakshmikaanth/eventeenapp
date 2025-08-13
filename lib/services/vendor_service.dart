import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vendor.dart';

class VendorService {
  static final VendorService _instance = VendorService._internal();
  factory VendorService() => _instance;
  VendorService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  // Cache for vendors to improve performance
  List<Vendor>? _cachedVendors;
  DateTime? _lastCacheTime;
  static const Duration _cacheExpiry = Duration(minutes: 5);

  /// Fetch all vendors from Supabase
  Future<List<Vendor>> _fetchAllVendors() async {
    if (_isCacheValid()) {
      return _cachedVendors!;
    }

    try {
      final response = await _supabase.from('vendors').select('*');

      final vendors = <Vendor>[];
      for (final vendorJson in response) {
        try {
          final vendor = Vendor.fromJson(vendorJson);
          vendors.add(vendor);
        } catch (e) {
          // Log parsing errors for debugging if needed
          debugPrint('Error parsing vendor: $e');
        }
      }

      // Filter active vendors and sort by rating
      final activeVendors = vendors.where((vendor) => vendor.isActive).toList();
      activeVendors.sort((a, b) => b.rating.compareTo(a.rating));

      _cachedVendors = activeVendors;
      _lastCacheTime = DateTime.now();

      return activeVendors;
    } catch (e) {
      throw Exception('Failed to fetch vendors: $e');
    }
  }

  /// Get all vendors with optional filtering
  Future<List<Vendor>> getVendors({
    String? category,
    String? city,
    bool? isFeatured,
    bool? isVerified,
    int? limit,
    int? offset,
  }) async {
    var vendors = await _fetchAllVendors();

    // Apply filters in Dart
    if (category != null) {
      vendors = vendors.where((v) => v.category == category).toList();
    }

    if (city != null) {
      vendors = vendors.where((v) => v.city == city).toList();
    }

    if (isFeatured != null) {
      vendors = vendors.where((v) => v.isFeatured == isFeatured).toList();
    }

    if (isVerified != null) {
      vendors = vendors.where((v) => v.isVerified == isVerified).toList();
    }

    // Apply pagination
    if (offset != null) {
      vendors = vendors.skip(offset).toList();
    }

    if (limit != null) {
      vendors = vendors.take(limit).toList();
    }

    return vendors;
  }

  /// Get vendors by category with caching
  Future<List<Vendor>> getVendorsByCategory(String category) async {
    final allVendors = await _fetchAllVendors();

    // Debug: Show all vendors and their categories
    if (kDebugMode) {
      print('🔍 Looking for category: "$category"');
      print('📊 Total vendors found: ${allVendors.length}');
      print('📂 All vendor categories in database:');
      for (final vendor in allVendors) {
        print('  - "${vendor.name}" has category: "${vendor.category}"');
      }
    }

    // Try exact match first
    var vendors = allVendors.where((v) => v.category == category).toList();

    // If no exact match, try case-insensitive and flexible matching
    if (vendors.isEmpty && category != null) {
      vendors = allVendors.where((v) {
        final vendorCategory = v.category.toLowerCase().trim();
        final searchCategory = category.toLowerCase().trim();

        // Handle common variations
        return vendorCategory == searchCategory ||
            vendorCategory == '${searchCategory}s' ||
            vendorCategory == searchCategory.replaceAll('s', '') ||
            (searchCategory == 'photographers' &&
                (vendorCategory == 'photography' ||
                    vendorCategory == 'photographer')) ||
            (searchCategory == 'videographers' &&
                (vendorCategory == 'videography' ||
                    vendorCategory == 'videographer')) ||
            (searchCategory == 'dj' && vendorCategory == 'dj services') ||
            (searchCategory == 'wedding' &&
                vendorCategory == 'wedding planners');
      }).toList();
    }

    if (kDebugMode) {
      print('✅ Found ${vendors.length} vendors for category "$category"');
      if (vendors.isNotEmpty) {
        print('📋 Matching vendors:');
        for (final vendor in vendors) {
          print('  - ${vendor.name} (${vendor.category})');
        }
      }
    }

    return vendors;
  }

  /// Get featured vendors
  Future<List<Vendor>> getFeaturedVendors({int limit = 10}) async {
    return await getVendors(isFeatured: true, limit: limit);
  }

  /// Get top-rated vendors
  Future<List<Vendor>> getTopRatedVendors({int limit = 10}) async {
    var vendors = await _fetchAllVendors();

    vendors = vendors.where((v) => v.rating >= 4.5).toList();

    vendors.sort((a, b) {
      final ratingComparison = b.rating.compareTo(a.rating);
      if (ratingComparison != 0) return ratingComparison;
      return b.reviewCount.compareTo(a.reviewCount);
    });

    return vendors.take(limit).toList();
  }

  /// Get vendors by multiple categories
  Future<Map<String, List<Vendor>>> getVendorsByCategories(
      List<String> categories) async {
    final allVendors = await _fetchAllVendors();

    // Group vendors by category with exact matching
    final Map<String, List<Vendor>> groupedVendors = {};
    for (String category in categories) {
      final categoryVendors = allVendors
          .where((vendor) => vendor.category == category) // Exact match
          .toList();
      groupedVendors[category] = categoryVendors;
    }

    return groupedVendors;
  }

  /// Search vendors by name or services
  Future<List<Vendor>> searchVendors(String query) async {
    final vendors = await _fetchAllVendors();

    final results = vendors
        .where((v) =>
            v.name.toLowerCase().contains(query.toLowerCase()) ||
            v.description?.toLowerCase().contains(query.toLowerCase()) ==
                true ||
            v.services?.any((service) =>
                    service.toLowerCase().contains(query.toLowerCase())) ==
                true)
        .toList();

    return results;
  }

  /// Get vendor by ID
  Future<Vendor?> getVendorById(String id) async {
    try {
      final vendors = await _fetchAllVendors();
      final vendor = vendors.firstWhere((v) => v.id == id);
      return vendor;
    } catch (e) {
      return null;
    }
  }

  /// Get vendors in a specific city
  Future<List<Vendor>> getVendorsByCity(String city) async {
    return await getVendors(city: city);
  }

  /// Set up real-time subscription for vendors
  Stream<List<Vendor>> subscribeToVendors({String? category}) {
    return Stream.periodic(const Duration(seconds: 30), (count) async {
      clearCache(); // Clear cache to force refresh
      var vendors = await _fetchAllVendors();
      if (category != null) {
        vendors = vendors.where((v) => v.category == category).toList();
      }
      return vendors;
    }).asyncMap((vendorsFuture) => vendorsFuture);
  }

  /// Get photographers specifically
  Future<List<Vendor>> getPhotographers() async {
    return await getVendorsByCategory(VendorCategory.photographers);
  }

  /// Get vendors by videography category (maps to Videographers)
  Future<List<Vendor>> getVideographers() async {
    return await getVendorsByCategory(VendorCategory.videographers);
  }

  /// Get vendors by DJ category
  Future<List<Vendor>> getDJServices() async {
    return await getVendorsByCategory(VendorCategory.dj);
  }

  /// Get vendors by wedding category (maps to Wedding Planners)
  Future<List<Vendor>> getWeddingPlanners() async {
    return await getVendorsByCategory(VendorCategory.wedding);
  }

  /// Get vendors by mehandi category (maps to Mehandi Artists)
  Future<List<Vendor>> getMehandiArtists() async {
    return await getVendorsByCategory(VendorCategory.mehandi);
  }

  /// Get vendors by musicians category
  Future<List<Vendor>> getMusicians() async {
    return await getVendorsByCategory(VendorCategory.musicians);
  }

  /// Get all vendors grouped by their exact categories
  Future<Map<String, List<Vendor>>> getAllVendorsGrouped() async {
    final allVendors = await _fetchAllVendors();

    // Group vendors by their exact category from database
    final Map<String, List<Vendor>> groupedVendors = {};

    for (final vendor in allVendors) {
      final category = vendor.category; // Use exact category from database
      if (groupedVendors[category] == null) {
        groupedVendors[category] = [];
      }
      groupedVendors[category]!.add(vendor);
    }

    return groupedVendors;
  }

  /// Clear cache
  void clearCache() {
    _cachedVendors = null;
    _lastCacheTime = null;
  }

  /// Check if cache is valid
  bool _isCacheValid() {
    if (_cachedVendors == null || _lastCacheTime == null) {
      return false;
    }
    return DateTime.now().difference(_lastCacheTime!) < _cacheExpiry;
  }

  /// Get vendor statistics
  Future<Map<String, dynamic>> getVendorStats() async {
    try {
      final allVendors = await _fetchAllVendors();
      final categoryCount = <String, int>{};

      for (final vendor in allVendors) {
        categoryCount[vendor.category] =
            (categoryCount[vendor.category] ?? 0) + 1;
      }

      final stats = {
        'total_vendors': allVendors.length,
        'category_count': categoryCount,
        'average_rating': allVendors.isEmpty
            ? 0.0
            : allVendors.map((v) => v.rating).reduce((a, b) => a + b) /
                allVendors.length,
      };

      return stats;
    } catch (e) {
      return {
        'total_vendors': 0,
        'category_count': {},
        'average_rating': 0.0,
      };
    }
  }

  /// Debug method to see all vendors and their exact categories
  Future<void> debugPrintAllVendors() async {
    if (kDebugMode) {
      try {
        final allVendors = await _fetchAllVendors();
        print('\n🔍 === DEBUG: ALL VENDORS IN DATABASE ===');
        print('📊 Total vendors: ${allVendors.length}');
        print('');

        if (allVendors.isEmpty) {
          print('❌ No vendors found in database!');
          print('   This could mean:');
          print('   1. No data has been uploaded');
          print('   2. Database connection issue');
          print('   3. Supabase query problem');
        } else {
          final categories = <String, List<String>>{};

          for (final vendor in allVendors) {
            print('📋 Vendor: "${vendor.name}"');
            print('   Category: "${vendor.category}"');
            print('   Location: ${vendor.city}, ${vendor.state}');
            print('   Active: ${vendor.isActive}');
            print('   ID: ${vendor.id}');
            print('');

            if (!categories.containsKey(vendor.category)) {
              categories[vendor.category] = [];
            }
            categories[vendor.category]!.add(vendor.name);
          }

          print('📂 === CATEGORIES SUMMARY ===');
          categories.forEach((category, vendorNames) {
            print('🏷️  "$category": ${vendorNames.length} vendors');
            for (final name in vendorNames) {
              print('    - $name');
            }
            print('');
          });
        }
        print('🔍 === END DEBUG ===\n');
      } catch (e) {
        print('❌ Debug error: $e');
      }
    }
  }
}
