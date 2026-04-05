import 'enums.dart';

class Business {
  final String businessId;
  final String name;
  final BusinessType type;
  final String address;
  final String? logo;
  final String? website;
  final Map<String, String> socialLinks;
  final VenueMode mode;

  const Business({
    required this.businessId,
    required this.name,
    required this.type,
    required this.address,
    this.logo,
    this.website,
    this.socialLinks = const {},
    required this.mode,
  });

  Map<String, dynamic> toJson() => {
        'businessId': businessId,
        'name': name,
        'type': type.name,
        'address': address,
        'logo': logo,
        'website': website,
        'socialLinks': socialLinks,
        'mode': mode.name,
      };

  factory Business.fromJson(Map<String, dynamic> json) => Business(
        businessId: json['businessId'] as String,
        name: json['name'] as String,
        type: BusinessType.values.byName(json['type'] as String),
        address: json['address'] as String,
        logo: json['logo'] as String?,
        website: json['website'] as String?,
        socialLinks: Map<String, String>.from(json['socialLinks'] ?? {}),
        mode: VenueMode.values.byName(json['mode'] as String),
      );
}
