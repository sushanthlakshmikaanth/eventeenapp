class Vendor {
  final String id;
  final String name;
  final String category;
  final String? subcategory;
  final String? description;
  final String location;
  final String city;
  final String state;
  final int? priceRangeMin;
  final int? priceRangeMax;
  final String currency;
  final double rating;
  final int reviewCount;
  final String? phone;
  final String? email;
  final String? website;
  final Map<String, dynamic>? socialMedia;
  final List<String>? portfolioImages;
  final List<String>? services;
  final Map<String, dynamic>? availability;
  final bool isVerified;
  final bool isFeatured;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Vendor({
    required this.id,
    required this.name,
    required this.category,
    this.subcategory,
    this.description,
    required this.location,
    required this.city,
    required this.state,
    this.priceRangeMin,
    this.priceRangeMax,
    this.currency = '₹',
    this.rating = 0.0,
    this.reviewCount = 0,
    this.phone,
    this.email,
    this.website,
    this.socialMedia,
    this.portfolioImages,
    this.services,
    this.availability,
    this.isVerified = false,
    this.isFeatured = false,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      subcategory: json['subcategory']?.toString(),
      description: json['description']?.toString(),
      location: json['location']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      priceRangeMin: _parseToInt(json['price_range_min']),
      priceRangeMax: _parseToInt(json['price_range_max']),
      currency: json['currency']?.toString() ?? '₹',
      rating: _parseToDouble(json['rating']) ?? 0.0,
      reviewCount: _parseToInt(json['review_count']) ?? 0,
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      website: json['website']?.toString(),
      socialMedia: json['social_media'] as Map<String, dynamic>?,
      portfolioImages: _parseToStringList(json['portfolio_images']),
      services: _parseToStringList(json['services']),
      availability: json['availability'] as Map<String, dynamic>?,
      isVerified: _parseToBool(json['is_verified']) ?? false,
      isFeatured: _parseToBool(json['is_featured']) ?? false,
      isActive: _parseToBool(json['is_active']) ?? true,
      createdAt: _parseToDateTime(json['created_at']) ?? DateTime.now(),
      updatedAt: _parseToDateTime(json['updated_at']) ?? DateTime.now(),
    );
  }

  // Helper methods for safe type conversion
  static int? _parseToInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }

  static double? _parseToDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static bool? _parseToBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    if (value is int) return value == 1;
    return null;
  }

  static List<String>? _parseToStringList(dynamic value) {
    if (value == null) return null;
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    return null;
  }

  static DateTime? _parseToDateTime(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'subcategory': subcategory,
      'description': description,
      'location': location,
      'city': city,
      'state': state,
      'price_range_min': priceRangeMin,
      'price_range_max': priceRangeMax,
      'currency': currency,
      'rating': rating,
      'review_count': reviewCount,
      'phone': phone,
      'email': email,
      'website': website,
      'social_media': socialMedia,
      'portfolio_images': portfolioImages,
      'services': services,
      'availability': availability,
      'is_verified': isVerified,
      'is_featured': isFeatured,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get priceRange {
    if (priceRangeMin != null && priceRangeMax != null) {
      return '$currency${priceRangeMin!.toString()} - $currency${priceRangeMax!.toString()}';
    } else if (priceRangeMin != null) {
      return 'Starting from $currency${priceRangeMin!.toString()}';
    } else {
      return 'Contact for pricing';
    }
  }

  String get displayLocation {
    return '$location, $city';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Vendor && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// Vendor categories enum for better type safety
class VendorCategory {
  static const String videographers = 'Videographers';
  static const String photographers = 'Photographers';
  static const String dj = 'DJ';
  static const String wedding = 'Wedding';
  static const String mehandi = 'Mehandi';
  static const String musicians = 'Musicians';
  static const String catering = 'Catering';
  static const String decorators = 'Decorators';
  static const String florists = 'Florists';
  static const String venues = 'Venues';
  static const String transportation = 'Transportation';
  static const String security = 'Security';
  static const String entertainment = 'Entertainment';

  static const List<String> all = [
    videographers,
    photographers,
    dj,
    wedding,
    mehandi,
    musicians,
    catering,
    decorators,
    florists,
    venues,
    transportation,
    security,
    entertainment,
  ];

  static String getDisplayName(String category) {
    switch (category) {
      case videographers:
        return 'Videographers';
      case photographers:
        return 'Photographers';
      case dj:
        return 'DJ Services';
      case wedding:
        return 'Wedding Planners';
      case mehandi:
        return 'Mehandi Artists';
      case musicians:
        return 'Musicians';
      case catering:
        return 'Catering';
      case decorators:
        return 'Decorators';
      case florists:
        return 'Florists';
      case venues:
        return 'Venues';
      case transportation:
        return 'Transportation';
      case security:
        return 'Security';
      case entertainment:
        return 'Entertainment';
      default:
        return category; // Return the category as-is if not found
    }
  }

  /// Get category for database storage (ensures exact match)
  static String getDatabaseCategory(String displayCategory) {
    switch (displayCategory.toLowerCase()) {
      case 'videographers':
      case 'videographer':
        return videographers;
      case 'photographers':
      case 'photographer':
      case 'photography':
        return photographers;
      case 'dj':
      case 'dj services':
      case 'disc jockey':
        return dj;
      case 'wedding':
      case 'wedding planners':
      case 'wedding planner':
        return wedding;
      case 'mehandi':
      case 'mehandi artists':
      case 'mehandi artist':
      case 'henna':
        return mehandi;
      case 'musicians':
      case 'musician':
      case 'music':
        return musicians;
      case 'catering':
      case 'caterer':
        return catering;
      case 'decorators':
      case 'decorator':
      case 'decoration':
        return decorators;
      case 'florists':
      case 'florist':
      case 'flowers':
        return florists;
      case 'venues':
      case 'venue':
        return venues;
      case 'transportation':
      case 'transport':
        return transportation;
      case 'security':
        return security;
      case 'entertainment':
        return entertainment;
      default:
        return displayCategory; // Return as-is if no match
    }
  }

  /// Check if a category is valid
  static bool isValidCategory(String category) {
    return all.contains(category);
  }
}
