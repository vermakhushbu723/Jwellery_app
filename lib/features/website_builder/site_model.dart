import 'package:flutter/material.dart';

import '../../data/api_client.dart';

/// One featured product shown on the website.
class FeaturedItem {
  String name;
  String detail;
  String price;
  IconData icon;
  FeaturedItem({
    required this.name,
    required this.detail,
    required this.price,
    this.icon = Icons.diamond_outlined,
  });
}

/// One collection / category card.
class CollectionItem {
  String name;
  IconData icon;
  CollectionItem(this.name, this.icon);
}

/// A headline stat on the About page.
class StatItem {
  String value;
  String label;
  StatItem(this.value, this.label);
}

/// A customer testimonial.
class Testimonial {
  String name;
  String text;
  Testimonial(this.name, this.text);
}

/// All editable website content. The Website Builder edits one instance and
/// saves it with [toJson]; visitors get their own copy from the public API.
class SiteData extends ChangeNotifier {
  // Branding
  String businessName;
  Color accent;
  String announcement;

  // Hero
  String heroEyebrow;
  String heroHeading;
  String heroSub;
  String heroCta;

  // Sections
  final List<CollectionItem> collections;
  final List<FeaturedItem> featured;

  // About
  String aboutTitle;
  String aboutText;
  final List<StatItem> stats;

  // Offer
  String offerTitle;
  String offerSub;

  // Gallery
  int galleryCount;

  final List<Testimonial> testimonials;

  // Contact
  String address;
  String phone;
  String whatsapp;
  String hours;

  /// Address part of the public page: `/site/slug`.
  final String slug;

  static const _collectionIcons = {
    'Gold': Icons.workspace_premium_rounded,
    'Diamond': Icons.diamond_rounded,
    'Silver': Icons.brightness_7_rounded,
    'Bridal': Icons.favorite_rounded,
  };

  /// From an API response `{slug, content}`.
  factory SiteData.fromJson(Json j) => SiteData._(j['slug'], j['content']);

  SiteData._(this.slug, Json c)
    : businessName = c['businessName'],
      accent = Color(c['accent']),
      announcement = c['announcement'],
      heroEyebrow = c['heroEyebrow'],
      heroHeading = c['heroHeading'],
      heroSub = c['heroSub'],
      heroCta = c['heroCta'],
      collections = [
        for (final String name in c['collections'])
          CollectionItem(
            name,
            _collectionIcons[name] ?? Icons.diamond_outlined,
          ),
      ],
      featured = [
        for (final f in c['featured'])
          FeaturedItem(name: f['name'], detail: f['detail'], price: f['price']),
      ],
      aboutTitle = c['aboutTitle'],
      aboutText = c['aboutText'],
      stats = [for (final s in c['stats']) StatItem(s['value'], s['label'])],
      offerTitle = c['offerTitle'],
      offerSub = c['offerSub'],
      galleryCount = 8,
      testimonials = [
        for (final t in c['testimonials']) Testimonial(t['name'], t['text']),
      ],
      address = c['address'],
      phone = c['phone'],
      whatsapp = c['whatsapp'],
      hours = c['hours'];

  Json toJson() => {
    'businessName': businessName,
    'accent': accent.toARGB32(),
    'announcement': announcement,
    'heroEyebrow': heroEyebrow,
    'heroHeading': heroHeading,
    'heroSub': heroSub,
    'heroCta': heroCta,
    'collections': [for (final c in collections) c.name],
    'featured': [
      for (final f in featured)
        {'name': f.name, 'detail': f.detail, 'price': f.price},
    ],
    'aboutTitle': aboutTitle,
    'aboutText': aboutText,
    'stats': [
      for (final s in stats) {'value': s.value, 'label': s.label},
    ],
    'offerTitle': offerTitle,
    'offerSub': offerSub,
    'testimonials': [
      for (final t in testimonials) {'name': t.name, 'text': t.text},
    ],
    'address': address,
    'phone': phone,
    'whatsapp': whatsapp,
    'hours': hours,
  };

  /// Full link on web, path only inside the mobile app.
  String get publicUrl => Uri.base.scheme.startsWith('http')
      ? '${Uri.base.origin}/site/$slug'
      : '/site/$slug';

  /// Notify listeners after any edit.
  void touch() => notifyListeners();

  void addFeatured() {
    featured.add(
      FeaturedItem(name: 'New Product', detail: 'Gold 22K', price: '₹0'),
    );
    notifyListeners();
  }

  void removeFeatured(FeaturedItem item) {
    featured.remove(item);
    notifyListeners();
  }

  void addTestimonial() {
    testimonials.add(Testimonial('Customer', 'Great experience!'));
    notifyListeners();
  }

  void removeTestimonial(Testimonial t) {
    testimonials.remove(t);
    notifyListeners();
  }
}
