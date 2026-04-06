import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:did_i_feed_my_pet/theme.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF2A2A35)),
                  ),
                  Text(
                    'Legal',
                    style: context.textStyles.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF2A2A35)),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const _LegalCard(
                title: 'Privacy Policy',
                icon: Icons.privacy_tip_outlined,
                body: 'All data is stored locally on your device. We do not collect, '
                    'transmit, or store personal data. No account is required.\n\n'
                    'Purchases are processed by Google Play. We do not receive your payment details.',
              ),
              const SizedBox(height: AppSpacing.md),
              const _LegalCard(
                title: 'Terms of Use',
                icon: Icons.gavel_outlined,
                body: 'This app is provided "as is" without warranties of any kind. '
                    'You are responsible for your pet\'s feeding schedule and health needs.\n\n'
                    'DidIFeedMyPet LLC is not liable for damages arising from use of the app.',
              ),
              const SizedBox(height: AppSpacing.md),
              _LegalCard(
                title: 'Subscriptions',
                icon: Icons.workspace_premium_outlined,
                body: 'Premium is a one-time purchase processed by Google Play. '
                    'For issues, contact us at aimpang8730@gmail.com.',
              ),
              const SizedBox(height: AppSpacing.md),
              const _LegalCard(
                title: 'Contact',
                icon: Icons.mail_outline_rounded,
                body: 'DidIFeedMyPet LLC\naimpang8730@gmail.com',
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegalCard extends StatelessWidget {
  const _LegalCard({required this.title, required this.icon, required this.body});

  final String title;
  final IconData icon;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE0E0E8)),
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: const Color(0xFFE6E6FA), borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: const Color(0xFF2D2D4A), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: context.textStyles.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF2A2A35)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SelectableText(
            body,
            style: context.textStyles.bodyMedium?.copyWith(color: const Color(0xFF45454F), height: 1.45),
          ),
        ],
      ),
    );
  }
}
