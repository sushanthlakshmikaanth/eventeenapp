import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DebugVendorTest extends StatefulWidget {
  const DebugVendorTest({super.key});

  @override
  State<DebugVendorTest> createState() => _DebugVendorTestState();
}

class _DebugVendorTestState extends State<DebugVendorTest> {
  final SupabaseClient _supabase = Supabase.instance.client;
  String _debugInfo = 'Starting test...';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _runTests();
  }

  Future<void> _runTests() async {
    setState(() {
      _isLoading = true;
      _debugInfo = 'Running Supabase tests...\n\n';
    });

    try {
      // Test 1: Check Supabase connection
      _addDebugInfo('✅ Supabase client initialized');

      // Test 2: Try to fetch from vendors table
      _addDebugInfo('\n🔍 Testing vendors table access...');

      final response = await _supabase
          .from('vendors')
          .select('*')
          .limit(20); // Get more vendors to see all categories

      _addDebugInfo('✅ Successfully connected to vendors table');
      _addDebugInfo('Response type: ${response.runtimeType}');
      _addDebugInfo('Response length: ${response.length}');

      if (response.isEmpty) {
        _addDebugInfo('⚠️ No vendors found in the table');
        _addDebugInfo(
            'Please check if you have added vendor data to your Supabase table');
      } else {
        _addDebugInfo('\n📊 Sample vendor data:');
        for (int i = 0; i < response.length && i < 5; i++) {
          final vendor = response[i];
          _addDebugInfo('Vendor ${i + 1}:');
          _addDebugInfo('  - ID: ${vendor['id']}');
          _addDebugInfo('  - Name: ${vendor['name']}');
          _addDebugInfo(
              '  - Category: "${vendor['category']}" (Type: ${vendor['category'].runtimeType})');
          _addDebugInfo('  - City: ${vendor['city']}');
          _addDebugInfo('  - Rating: ${vendor['rating']}');
          _addDebugInfo('  - Is Active: ${vendor['is_active']}');
          _addDebugInfo('  - Is Featured: ${vendor['is_featured']}');
          _addDebugInfo('');
        }

        // Test 3: Analyze all categories in database
        _addDebugInfo('\n🏗️ CATEGORY ANALYSIS:');
        final categories = <String, int>{};
        final uniqueCategories = <String>{};

        for (final vendor in response) {
          final category = vendor['category']?.toString() ?? 'NULL';
          categories[category] = (categories[category] ?? 0) + 1;
          uniqueCategories.add(category);
        }

        _addDebugInfo('📂 All unique categories found in database:');
        for (final category in uniqueCategories) {
          _addDebugInfo('  - "$category" (${categories[category]} vendors)');
        }

        // Test 4: Check what app is looking for vs what's in database
        _addDebugInfo('\n🎯 APP vs DATABASE COMPARISON:');
        final appCategories = [
          'Photographers',
          'Videographers',
          'DJ',
          'Wedding',
          'Mehandi',
          'Musicians'
        ];

        for (final appCategory in appCategories) {
          final found = uniqueCategories.contains(appCategory);
          _addDebugInfo(
              'App looks for: "$appCategory" - Found: ${found ? "✅ YES" : "❌ NO"}');

          if (!found) {
            // Look for similar categories
            final similar = uniqueCategories
                .where((dbCat) =>
                    dbCat.toLowerCase().contains(appCategory.toLowerCase()) ||
                    appCategory.toLowerCase().contains(dbCat.toLowerCase()))
                .toList();

            if (similar.isNotEmpty) {
              _addDebugInfo('  └─ Similar in DB: ${similar.join(", ")}');
            }
          }
        }

        // Test 5: Show exact filter test
        _addDebugInfo('\n🔍 FILTER TEST:');
        final photographersInDb =
            response.where((v) => v['category'] == 'Photographers').length;
        final videographersInDb =
            response.where((v) => v['category'] == 'Videographers').length;
        final djInDb = response.where((v) => v['category'] == 'DJ').length;

        _addDebugInfo('Exact matches for app categories:');
        _addDebugInfo('  - "Photographers": $photographersInDb vendors');
        _addDebugInfo('  - "Videographers": $videographersInDb vendors');
        _addDebugInfo('  - "DJ": $djInDb vendors');

        // Test 6: Show data structure
        _addDebugInfo('\n🔧 FIRST VENDOR FULL STRUCTURE:');
        final firstVendor = response[0];
        _addDebugInfo('All fields in first vendor:');
        firstVendor.forEach((key, value) {
          _addDebugInfo('  - $key: ${value.runtimeType} = "$value"');
        });
      }

      _addDebugInfo('\n✅ All tests completed successfully!');
    } catch (e) {
      _addDebugInfo('\n❌ Error occurred: $e');
      _addDebugInfo('Stack trace: ${StackTrace.current}');
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _addDebugInfo(String info) {
    setState(() {
      _debugInfo += '$info\n';
    });
    print(info); // Also print to console
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor Debug Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _runTests,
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
                  _debugInfo,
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
}
