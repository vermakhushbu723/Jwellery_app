import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// One featured product shown on the website.
class FeaturedItem {
  String name;
  String detail;
  String price;
  IconData icon;
  FeaturedItem(
      {required this.name,
      required this.detail,
      required this.price,
      this.icon = Icons.diamond_outlined});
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

/// All editable website content. A single shared instance (`siteData`) is
/// used by both the Website Builder editor and the published site, so edits
/// are reflected live. Pure local state — no backend.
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

  SiteData({
    required this.businessName,
    required this.accent,
    required this.announcement,
    required this.heroEyebrow,
    required this.heroHeading,
    required this.heroSub,
    required this.heroCta,
    required this.collections,
    required this.featured,
    required this.aboutTitle,
    required this.aboutText,
    required this.stats,
    required this.offerTitle,
    required this.offerSub,
    required this.galleryCount,
    required this.testimonials,
    required this.address,
    required this.phone,
    required this.whatsapp,
    required this.hours,
  });

  String get demoDomain =>
      'www.${businessName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')}.jewelsite.in';

  /// Notify listeners after any edit.
  void touch() => notifyListeners();

  void addFeatured() {
    featured.add(FeaturedItem(
        name: 'New Product', detail: 'Gold 22K', price: '₹0'));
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

  /// Demo seed content.
  factory SiteData.demo() => SiteData(
        businessName: 'Shree Gold Palace',
        accent: AppColors.gold,
        announcement:
            '✦  Festive Offer — Zero making charges on gold coins  ·  Free insured shipping  ✦',
        heroEyebrow: 'TIMELESS ELEGANCE',
        heroHeading: 'Handcrafted Jewellery for Every Celebration',
        heroSub:
            'Discover our exquisite collection of gold, diamond and silver jewellery — certified purity, transparent pricing and designs that last for generations.',
        heroCta: 'Explore Collection',
        collections: [
          CollectionItem('Gold', Icons.workspace_premium_rounded),
          CollectionItem('Diamond', Icons.diamond_rounded),
          CollectionItem('Silver', Icons.brightness_7_rounded),
          CollectionItem('Bridal', Icons.favorite_rounded),
        ],
        featured: [
          FeaturedItem(
              name: 'Antique Bridal Necklace',
              detail: 'Gold 22K · 44 g',
              price: '₹4,26,800'),
          FeaturedItem(
              name: 'Diamond Solitaire Ring',
              detail: '18K · VVS1',
              price: '₹89,500'),
          FeaturedItem(
              name: 'Rope Gold Chain 20"',
              detail: 'Gold 22K · 18 g',
              price: '₹1,74,600'),
          FeaturedItem(
              name: 'Jadau Kundan Earrings',
              detail: 'Gold 22K',
              price: '₹1,12,000'),
        ],
        aboutTitle: 'Crafting Trust Since 1978',
        aboutText:
            'For over four decades, our family has crafted jewellery that blends traditional artistry with modern design. Every piece is BIS hallmarked, transparently priced by weight and purity, and backed by lifetime buy-back and exchange.',
        stats: [
          StatItem('45+', 'Years of Trust'),
          StatItem('50K+', 'Happy Customers'),
          StatItem('100%', 'BIS Hallmarked'),
          StatItem('25+', 'Master Artisans'),
        ],
        offerTitle: 'Flat 50% off on Making Charges',
        offerSub: 'On all gold jewellery above 10g. Offer ends this month.',
        galleryCount: 8,
        testimonials: [
          Testimonial('Sunita A.',
              'Beautiful bridal set and honest pricing. Highly recommend!'),
          Testimonial('Deepak M.',
              'Transparent weight and purity. Smooth buying experience.'),
          Testimonial('Fatima S.',
              'Loved the collection and the lifetime exchange policy.'),
        ],
        address: 'Johari Bazaar, Jaipur, Rajasthan 302003',
        phone: '+91 141 000 0000  ·  +91 98290 00000',
        whatsapp: '+91 98290 00000',
        hours: 'Mon–Sat: 10:30 AM – 8:00 PM  ·  Sun: Closed',
      );
}

/// Shared singleton instance used across the builder and the live site.
final SiteData siteData = SiteData.demo();
