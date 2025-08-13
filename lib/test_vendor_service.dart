import 'package:flutter/material.dart';
import 'services/vendor_service.dart';
import 'models/vendor.dart';

class TestVendorService extends StatefulWidget {
  const TestVendorService({super.key});

  @override
  State<TestVendorService> createState() => _TestVendorServiceState();
}

class _TestVendorServiceState extends State<TestVendorService> {
  final VendorService _vendorService = VendorService();
  String _testResults = 'Ready to test VendorService...';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor Service Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow),
            onPressed: _isLoading ? null : _testVendorService,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isLoading) const LinearProgressIndicator(),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  _testResults,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _testVendorService() async {
    setState(() {
      _isLoading = true;
      _testResults = 'Testing VendorService...\n\n';
    });

    try {
      _addResult('🔍 Test 1: Getting all vendors...');
      final allVendors = await _vendorService.getVendors();
      _addResult('✅ Found ${allVendors.length} vendors');

      if (allVendors.isNotEmpty) {
        _addResult('\nSample vendors:');
        for (int i = 0; i < allVendors.length && i < 3; i++) {
          final vendor = allVendors[i];
          _addResult(
              '${i + 1}. ${vendor.name} (${vendor.category}) - Rating: ${vendor.rating}');
        }

        // Show all unique categories
        final categories = allVendors.map((v) => v.category).toSet().toList();
        _addResult('\n📂 All categories in database: $categories');
      }

      _addResult('\n📸 Test 2: Getting Photographers specifically...');
      final photographers = await _vendorService.getPhotographers();
      _addResult('✅ Found ${photographers.length} photographers');
      if (photographers.isNotEmpty) {
        _addResult('Photographer details:');
        for (final photographer in photographers) {
          _addResult(
              '  - ${photographer.name} (Category: "${photographer.category}")');
        }
      } else {
        _addResult('❌ No photographers found!');
        _addResult(
            'Check if you have vendors with category = "Photographers" in your database');
      }

      _addResult('\n🏷️ Test 3: Getting featured vendors...');
      final featuredVendors = await _vendorService.getFeaturedVendors(limit: 5);
      _addResult('✅ Found ${featuredVendors.length} featured vendors');

      _addResult('\n⭐ Test 4: Getting top-rated vendors...');
      final topRatedVendors = await _vendorService.getTopRatedVendors(limit: 5);
      _addResult('✅ Found ${topRatedVendors.length} top-rated vendors');

      _addResult('\n📊 Test 5: Testing exact category mapping...');
      final testCategories = [
        VendorCategory.photographers,
        VendorCategory.videographers,
        VendorCategory.dj,
        VendorCategory.wedding,
        VendorCategory.mehandi,
        VendorCategory.musicians,
      ];

      _addResult('Testing these exact categories:');
      for (final category in testCategories) {
        _addResult('  - "$category"');
      }

      final vendorsByCategories =
          await _vendorService.getVendorsByCategories(testCategories);
      _addResult('\nResults by category:');
      for (final entry in vendorsByCategories.entries) {
        _addResult('📂 ${entry.key}: ${entry.value.length} vendors');
        if (entry.value.isNotEmpty) {
          for (final vendor in entry.value.take(2)) {
            _addResult('  └─ ${vendor.name}');
          }
          if (entry.value.length > 2) {
            _addResult('  └─ ... and ${entry.value.length - 2} more');
          }
        }
      }

      _addResult('\n🔍 Test 6: Search test...');
      final searchResults = await _vendorService.searchVendors('photo');
      _addResult('✅ Search for "photo" found ${searchResults.length} vendors');

      _addResult('\n📈 Test 7: Getting vendor stats...');
      final stats = await _vendorService.getVendorStats();
      _addResult('✅ Stats: ${stats.toString()}');

      _addResult('\n🎯 Test 8: Category validation...');
      final sampleCategories = [
        'Photographers',
        'Photography',
        'photographers',
        'PHOTOGRAPHERS'
      ];
      for (final cat in sampleCategories) {
        final isValid = VendorCategory.isValidCategory(cat);
        final dbCategory = VendorCategory.getDatabaseCategory(cat);
        _addResult('Category "$cat" -> Valid: $isValid, DB: "$dbCategory"');
      }

      _addResult('\n✅ All tests completed successfully!');
    } catch (e) {
      _addResult('\n❌ Error: $e');
      _addResult('Stack trace: ${StackTrace.current}');
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _addResult(String result) {
    setState(() {
      _testResults += '$result\n';
    });
    print(result);
  }
}
