import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';

class PetSetupScreen extends StatefulWidget {
  const PetSetupScreen({super.key});

  @override
  State<PetSetupScreen> createState() => _PetSetupScreenState();
}

class _PetSetupScreenState extends State<PetSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  String _selectedType = 'Dog';

  final List<Map<String, dynamic>> _petTypes = [
    {'label': 'Dog', 'icon': Icons.pets},
    {'label': 'Cat', 'icon': Icons.auto_awesome},
    {'label': 'Fish', 'icon': Icons.water_drop},
    {'label': 'Bird', 'icon': Icons.flutter_dash},
    {'label': 'Rabbit', 'icon': Icons.cruelty_free},
    {'label': 'Other', 'icon': Icons.more_horiz},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _nextStep() {
    final name = _nameController.text.trim().isEmpty ? 'Luna' : _nameController.text.trim();
    context.push('/setup_schedule', extra: {
      'name': name,
      'type': _selectedType,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress bar
              Row(
                children: [
                  Expanded(child: Container(height: 6, decoration: BoxDecoration(color: const Color(0xFFA8B5A0), borderRadius: BorderRadius.circular(999)))),
                  const SizedBox(width: 8),
                  Expanded(child: Container(height: 6, decoration: BoxDecoration(color: const Color(0xFFA8B5A0), borderRadius: BorderRadius.circular(999)))),
                  const SizedBox(width: 8),
                  Expanded(child: Container(height: 6, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(999)))),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              
              Text(
                "Who's your furry (or scaly) friend?",
                style: context.textStyles.headlineMedium?.copyWith(
                  color: const Color(0xFF2A2A35),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Tell us a bit about your companion to personalize their feeding schedule.",
                style: context.textStyles.bodyMedium?.copyWith(
                  color: const Color(0xFF45454F),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              
              Text(
                "Pet Name",
                style: context.textStyles.labelLarge?.copyWith(
                  color: const Color(0xFF2A2A35),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: "e.g. Luna",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFA8B5A0), width: 2),
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
                style: const TextStyle(fontSize: 18),
              ),
              
              const SizedBox(height: AppSpacing.lg),
              Text(
                "Pet Type",
                style: context.textStyles.labelLarge?.copyWith(
                  color: const Color(0xFF2A2A35),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.0,
                ),
                itemCount: _petTypes.length,
                itemBuilder: (context, index) {
                  final type = _petTypes[index];
                  final isSelected = _selectedType == type['label'];
                  
                  return GestureDetector(
                    onTap: () => setState(() => _selectedType = type['label']),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFA8B5A0) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF8A9683) : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            type['icon'],
                            size: 32,
                            color: isSelected ? Colors.white : const Color(0xFF2A2A35),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            type['label'],
                            style: context.textStyles.labelMedium?.copyWith(
                              color: isSelected ? Colors.white : const Color(0xFF45454F),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                height: 120,
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8DCC4).withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const Icon(Icons.favorite, size: 48, color: Color(0xFFD4A5A5)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              
              ElevatedButton(
                onPressed: _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA8B5A0),
                  padding: const EdgeInsets.all(18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Next Step",
                      style: context.textStyles.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  "Step 2 of 3",
                  style: context.textStyles.labelSmall?.copyWith(color: Colors.grey.shade500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
