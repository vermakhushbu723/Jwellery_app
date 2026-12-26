import 'package:flutter/material.dart';

import '../../../data/api_client.dart';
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
          final form = _Form(slug: data.slug);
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

class _Form extends StatefulWidget {
  final String slug;
  const _Form({required this.slug});

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _message = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    var result = 'Enquiry sent. We will contact you soon.';
    try {
      await api.post('/public/sites/${widget.slug}/enquiries', {
        'name': _name.text,
        'mobile': _mobile.text,
        'message': _message.text,
      });
      _name.clear();
      _mobile.clear();
      _message.clear();
    } on ApiException catch (e) {
      result = e.status == 404
          ? 'Publish the website first to receive enquiries.'
          : e.message;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
  }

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
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Your name'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _mobile,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Mobile number'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _message,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Your enquiry',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _busy ? null : _send,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.burgundy,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text(_busy ? 'Sending…' : 'Send Enquiry'),
            ),
          ),
        ],
      ),
    );
  }
}
