import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Stack(
          children: [
            // Decorative blobs
            Positioned(
              left: -40,
              top: -80,
              child: _buildBlob(size: 200, color: const Color(0xFFA8B5A0)),
            ),
            Positioned(
              right: -50,
              bottom: 100,
              child: _buildBlob(size: 250, color: const Color(0xFFE8DCC4)),
            ),
            Positioned(
              right: 20,
              top: 50,
              child: _buildBlob(size: 180, color: const Color(0xFFD4A5A5)),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                
                // Icon Stack
                Center(
                  child: SizedBox(
                    width: 280,
                    height: 280,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                spreadRadius: 0,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.pets_rounded, size: 80, color: Color(0xFFA8B5A0)),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.favorite_rounded, size: 24, color: Color(0xFFD4A5A5)),
                                  const SizedBox(width: 24),
                                  const Icon(Icons.schedule_rounded, size: 24, color: Color(0xFFE8DCC4)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: AppSpacing.xl),
                
                // Text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      Text(
                        "Never wonder again:",
                        style: context.textStyles.headlineMedium?.copyWith(
                          color: const Color(0xFF45454F),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Did I feed my pet today?",
                        style: context.textStyles.headlineLarge?.copyWith(
                          color: const Color(0xFF2A2A35),
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "The simplest one-tap feeding reminder. Private, local, and built for peace of mind.",
                        style: context.textStyles.bodyLarge?.copyWith(
                          color: const Color(0xFF45454F),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                
                const Spacer(flex: 2),
                
                // Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton(
                        onPressed: () => context.push('/setup_pet'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE6E6FA), // primary
                          foregroundColor: const Color(0xFF2D2D4A), // on_primary
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 2,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Set up my pet",
                              style: context.textStyles.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_outline_rounded, size: 14, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text(
                            "100% Private • No Account Needed",
                            style: context.textStyles.labelMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: AppSpacing.xxl),
                
                // Footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Made with ", style: context.textStyles.labelSmall?.copyWith(color: Colors.grey.shade500)),
                    const Icon(Icons.favorite_rounded, size: 12, color: Color(0xFFD4A5A5)),
                    Text(" for pet parents", style: context.textStyles.labelSmall?.copyWith(color: Colors.grey.shade500)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlob({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.4),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(100),
          topRight: const Radius.circular(150),
          bottomRight: const Radius.circular(80),
          bottomLeft: const Radius.circular(120),
        ),
      ),
    );
  }
}
