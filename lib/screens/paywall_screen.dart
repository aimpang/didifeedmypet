import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../services/storage_service.dart';
import '../services/subscription_service.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  int _selectedIndex = 1; // 0=monthly, 1=yearly, 2=lifetime
  bool _isLoading = false;

  Widget _buildAvailabilityBanner(BuildContext context, SubscriptionService subscriptionService) {
    if (!subscriptionService.isInitialized) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE0E0E8)),
        ),
        child: Row(
          children: [
            const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Loading subscription options…',
                style: context.textStyles.bodyMedium?.copyWith(color: const Color(0xFF45454F)),
              ),
            ),
          ],
        ),
      );
    }

    if (subscriptionService.hasProducts) return const SizedBox.shrink();

    String title;
    String body;

    if (!subscriptionService.isAvailable) {
      title = 'Billing unavailable';
      body = subscriptionService.statusMessage ?? 'In-app purchases are not available on this device.';
    } else if (subscriptionService.statusMessage != null) {
      title = 'Subscription options unavailable';
      body = subscriptionService.statusMessage!;
    } else {
      title = 'No subscription packages available';
      body = 'Check your Google Play Console products and ensure they are active and published.';
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(color: Color(0xFFFFF2CC), shape: BoxShape.circle),
            child: const Icon(Icons.info_outline_rounded, color: Color(0xFF6B5600), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.textStyles.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: const Color(0xFF2A2A35)),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: context.textStyles.bodySmall?.copyWith(color: const Color(0xFF45454F), height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ProductDetails? get _selectedProduct {
    final subscriptionService = context.read<SubscriptionService>();
    if (_selectedIndex == 0) return subscriptionService.monthlyProduct;
    if (_selectedIndex == 1) return subscriptionService.yearlyProduct;
    return subscriptionService.lifetimeProduct;
  }

  void _purchase() async {
    final subscriptionService = context.read<SubscriptionService>();
    final product = _selectedProduct;
    
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No subscription products available")),
      );
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final started = await subscriptionService.purchaseProduct(product);
      
      if (!mounted) return;
      
      setState(() => _isLoading = false);
      
      if (started) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Complete the purchase in Google Play…")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Purchase failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final subscriptionService = context.watch<SubscriptionService>();
    final storage = context.watch<StorageService>();
    final monthlyProduct = subscriptionService.monthlyProduct;
    final yearlyProduct = subscriptionService.yearlyProduct;
    final lifetimeProduct = subscriptionService.lifetimeProduct;

    if (storage.isPremium) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.pop();
      });
    }
    
    return Scaffold(
      backgroundColor: const Color(0xFFFEFEFF), // background
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF45454F)),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: const CircleBorder(),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD1DC), // accent/secondary
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      "PREMIUM",
                      style: context.textStyles.labelMedium?.copyWith(
                        color: const Color(0xFF2A2A35),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              
              // Icon & Title
              Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD1DC),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        )
                      ],
                    ),
                    child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFF2A2A35), size: 40),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    "Unlock full peace of mind",
                    style: context.textStyles.headlineMedium?.copyWith(
                      color: const Color(0xFF2A2A35),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Give your pets the extra care they deserve with our premium features.",
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: const Color(0xFF45454F),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              _buildAvailabilityBanner(context, subscriptionService),
      if (!subscriptionService.hasProducts) const SizedBox(height: AppSpacing.xl),

              // Features
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE0E0E8)),
                ),
                child: Column(
                  children: [
                    _buildFeatureItem(context, "Up to 3 pets (Free: 1 pet)"),
                    const SizedBox(height: 16),
                    _buildFeatureItem(context, "Support for 3 meals per day"),
                    const SizedBox(height: 16),
                    _buildFeatureItem(context, "Custom pet photos & icons"),
                    const SizedBox(height: 16),
                    _buildFeatureItem(context, "Unlimited history & streaks"),
                    const SizedBox(height: 16),
                    _buildFeatureItem(context, "Premium notification sounds"),
                    const SizedBox(height: 16),
                    _buildFeatureItem(context, "Home-screen widget support"),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                "Choose your plan",
                style: context.textStyles.labelLarge?.copyWith(
                  color: const Color(0xFF45454F),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              if (monthlyProduct != null)
                _buildPriceOption(
                  context: context,
                  period: "Monthly",
                  price: monthlyProduct.price,
                  description: "Billed every month",
                  selected: _selectedIndex == 0,
                  isBestValue: false,
                  onTap: () => setState(() => _selectedIndex = 0),
                ),
              if (yearlyProduct != null)
                _buildPriceOption(
                  context: context,
                  period: "Yearly",
                  price: yearlyProduct.price,
                  description: "Best value — Save 27%",
                  selected: _selectedIndex == 1,
                  isBestValue: true,
                  onTap: () => setState(() => _selectedIndex = 1),
                ),
              if (lifetimeProduct != null)
                _buildPriceOption(
                  context: context,
                  period: "Lifetime",
                  price: lifetimeProduct.price,
                  description: "One-time payment, forever",
                  selected: _selectedIndex == 2,
                  isBestValue: false,
                  badge: "FOREVER",
                  onTap: () => setState(() => _selectedIndex = 2),
                ),
              
              const SizedBox(height: AppSpacing.lg),
              
              ElevatedButton(
                onPressed: (_isLoading || !subscriptionService.hasProducts) ? null : _purchase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE6E6FA), // primary
                  foregroundColor: const Color(0xFF2D2D4A), // on_primary
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
                child: _isLoading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.favorite_rounded, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          subscriptionService.hasProducts ? "Subscribe Now" : "Subscriptions unavailable",
                          style: context.textStyles.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              Column(
                children: [
                  Text(
                    "Cancel anytime • Local & private • No ads ever",
                    style: context.textStyles.bodySmall?.copyWith(color: const Color(0xFF45454F)),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => context.push('/legal'),
                        child: Text(
                          "Terms of Service",
                          style: context.textStyles.labelSmall?.copyWith(color: const Color(0xFF45454F)),
                        ),
                      ),
                      Container(margin: const EdgeInsets.symmetric(horizontal: 16), width: 1, height: 12, color: const Color(0xFFE0E0E8)),
                      GestureDetector(
                        onTap: () => context.push('/legal'),
                        child: Text(
                          "Privacy Policy",
                          style: context.textStyles.labelSmall?.copyWith(color: const Color(0xFF45454F)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(BuildContext context, String title) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: Color(0xFFB5EAD7), // success / tertiary
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, color: Color(0xFF1A4030), size: 16),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: context.textStyles.bodyMedium?.copyWith(
              color: const Color(0xFF2A2A35),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceOption({
    required BuildContext context,
    required String period,
    required String price,
    required String description,
    String? perMonth,
    required bool selected,
    required bool isBestValue,
    String? badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0xFFE6E6FA) : const Color(0xFFE0E0E8),
            width: 2,
          ),
          boxShadow: selected
            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16)]
            : null,
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? const Color(0xFFE6E6FA) : const Color(0xFFE0E0E8),
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE6E6FA),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        period,
                        style: context.textStyles.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2A2A35),
                        ),
                      ),
                      if (isBestValue || badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD1DC),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badge ?? "BEST VALUE",
                            style: context.textStyles.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2A2A35),
                            ),
                          ),
                        ),
                      ]
                    ],
                  ),
                  Text(
                    description,
                    style: context.textStyles.bodySmall?.copyWith(color: const Color(0xFF45454F)),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: context.textStyles.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2A2A35),
                  ),
                ),
                if (isBestValue && perMonth != null)
                  Text(
                    perMonth,
                    style: context.textStyles.labelSmall?.copyWith(color: Colors.grey),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
