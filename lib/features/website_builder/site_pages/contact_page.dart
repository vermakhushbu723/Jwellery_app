import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../site_model.dart';
import 'site_shared.dart';

/// Contact page — info plus enquiry form.
class SiteContactPage extends StatelessWidget {
  final SiteData data;
  const SiteContactPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      eyebrow: 'Get in touch',
      title: 'Visit or Enquire',
      accent: data.accent,
      child: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 720;
          final info = _Info(data: data);
          final form = _Form(accent: data.accent);
          if (!wide) {
            return Column(children: [info, const SizedBox(height: 24), form]);
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: info),
              const SizedBox(width: 40),
              Expanded(child: form),
            ],
          );
        },
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final SiteData data;
  const _Info({required this.data});

  @override
  Widget build(BuildContext context) {
    Widget row(IconData i, String t) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(i, color: data.accent, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(t, style: const TextStyle(height: 1.5))),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(Icons.location_on_rounded, '${data.businessName}, ${data.address}'),
        row(Icons.phone_rounded, data.phone),
        row(Icons.chat_rounded, 'WhatsApp: ${data.whatsapp}'),
        row(Icons.access_time_rounded, data.hours),
        const SizedBox(height: 16),
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: AppColors.beige,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.map_rounded, color: AppColors.burgundy, size: 34),
                SizedBox(height: 6),
                Text(
                  'Google Maps location',
                  style: TextStyle(color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Form extends StatelessWidget {
  final Color accent;
  const _Form({required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          const TextField(decoration: InputDecoration(labelText: 'Your name')),
          const SizedBox(height: 14),
          const TextField(
            decoration: InputDecoration(labelText: 'Mobile number'),
          ),
          const SizedBox(height: 14),
          const TextField(
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Your enquiry',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Enquiry sent (demo)')),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.burgundy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('Send Enquiry'),
            ),
          ),
        ],
      ),
    );
  }
}
