import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../data.dart';
import '../theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  String? _level;

  static const _levels = ['Year 1', 'Year 2', 'Year 3', 'Year 4'];
  static const _cardHeight = 430.0;

  @override
  void dispose() {
    _nameController.dispose();
    _nationalIdController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      await appState.completeOnboarding(_nameController.text.trim());
      if (mounted) context.go('/home');
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }
    if (value.trim().length < 2) {
      return 'Name is too short';
    }
    return null;
  }

  String? _validateNationalId(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your national ID';
    }
    if (value.trim().length != 14) {
      return 'National ID must be 14 digits';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final imageHeight = (constraints.maxHeight - _cardHeight).clamp(
              140.0,
              420.0,
            );

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  _WelcomeHeader(height: imageHeight),
                  const SizedBox(height: 12),
                  _FormCard(
                    formKey: _formKey,
                    nameController: _nameController,
                    nationalIdController: _nationalIdController,
                    level: _level,
                    levels: _levels,
                    validateName: _validateName,
                    validateNationalId: _validateNationalId,
                    onLevelChanged: (value) => setState(() => _level = value),
                    onSubmit: _submit,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  final double height;
  const _WelcomeHeader({required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset('lib/assets/hero.jpeg', fit: BoxFit.cover),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController nationalIdController;
  final String? level;
  final List<String> levels;
  final String? Function(String?) validateName;
  final String? Function(String?) validateNationalId;
  final ValueChanged<String?> onLevelChanged;
  final VoidCallback onSubmit;

  const _FormCard({
    required this.formKey,
    required this.nameController,
    required this.nationalIdController,
    required this.level,
    required this.levels,
    required this.validateName,
    required this.validateNationalId,
    required this.onLevelChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x266C4CF1),
            blurRadius: 30,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Student Sign In', style: textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(
              'Faculty of AI · Kafrelsheikh University',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: validateName,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: nationalIdController,
              keyboardType: TextInputType.number,
              maxLength: 14,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'National ID',
                prefixIcon: Icon(Icons.badge_outlined),
                counterText: '',
              ),
              validator: validateNationalId,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: level,
              decoration: const InputDecoration(
                labelText: 'Study level',
                prefixIcon: Icon(Icons.school_outlined),
              ),
              items: [
                for (final item in levels)
                  DropdownMenuItem(value: item, child: Text(item)),
              ],
              onChanged: onLevelChanged,
              validator: (value) =>
                  value == null ? 'Please choose your level' : null,
            ),
            const SizedBox(height: 16),
            _GradientButton(label: 'Get Started', onTap: onSubmit),
          ],
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GradientButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(18),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [AppColors.primaryLight, AppColors.primaryDark],
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, color: Colors.white, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
