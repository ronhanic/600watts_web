import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class WebsiteFooter extends StatelessWidget {
  const WebsiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF14181C),
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 24,
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 24,
        runSpacing: 12,
        children: [
          Text(
            '© ${DateTime.now().year} 600WATTS',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),

          TextButton(
            onPressed: () async {
              await launchUrl(
                Uri.base.resolve('/privacy/privacy.html'),
                webOnlyWindowName: '_blank',
              );
            },
            child: const Text(
              'Privacy Policy',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                decoration: TextDecoration.underline,
                decorationColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}