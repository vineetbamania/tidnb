import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tidnb_theme.dart';
import '../../state/tidnb_controller.dart';

/// Onboarding: The "3-Number Baseline" (§5.A).
/// Zero bank linking, zero OTPs, 100% on-device privacy.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller});

  final TidnbController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _incomeController = TextEditingController();
  final _commitmentsController = TextEditingController();
  final _freeHoursController = TextEditingController(text: '8');
  bool _submitting = false;

  @override
  void dispose() {
    _incomeController.dispose();
    _commitmentsController.dispose();
    _freeHoursController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    setState(() => _submitting = true);

    final income = double.parse(_incomeController.text.trim());
    final commitments = double.parse(_commitmentsController.text.trim());
    final freeHours = double.parse(_freeHoursController.text.trim());

    await widget.controller.saveBaseline(
      monthlyTakeHome: income,
      fixedCommitments: commitments,
      freeHoursPerWeek: freeHours,
    );

    if (mounted) {
      HapticFeedback.mediumImpact();
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TIDNB',
                  style: TidnbTheme.monoStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: TidnbColors.electricLime,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'QUIET SURFACE.\nHEAVY ENGINE.',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  'No bank links. No OTPs. Enter three honest numbers once so the engine can calculate your real Freedom Days and trap limits locally.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(height: 1.45, fontSize: 14),
                ),
                const SizedBox(height: 32),
                _BaselineField(
                  key: const Key('onboarding_income_field'),
                  controller: _incomeController,
                  label: '01 / MONTHLY TAKE-HOME INCOME (₹)',
                  hint: 'e.g. 120000',
                  validator: (val) {
                    final parsed = double.tryParse(val?.trim() ?? '');
                    if (parsed == null || !parsed.isFinite || parsed <= 0) {
                      return 'Enter your monthly take-home income';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                _BaselineField(
                  key: const Key('onboarding_commitments_field'),
                  controller: _commitmentsController,
                  label: '02 / FIXED MONTHLY COMMITMENTS (₹)',
                  hint: 'Rent, existing EMIs, non-negotiable bills',
                  validator: (val) {
                    final parsed = double.tryParse(val?.trim() ?? '');
                    if (parsed == null || !parsed.isFinite || parsed < 0) {
                      return 'Enter 0 or your fixed monthly bills';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                _BaselineField(
                  key: const Key('onboarding_hours_field'),
                  controller: _freeHoursController,
                  label: '03 / FREE LEISURE HOURS PER WEEK',
                  hint: 'e.g. 8',
                  validator: (val) {
                    final parsed = double.tryParse(val?.trim() ?? '');
                    if (parsed == null ||
                        !parsed.isFinite ||
                        parsed < 0 ||
                        parsed > 168) {
                      return 'Enter realistic free hours (0–168)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    key: const Key('onboarding_submit_button'),
                    onPressed: _submitting ? null : _submit,
                    child: Text(
                      _submitting ? 'CALIBRATING...' : 'LOCK IN BASELINE →',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    '100% ON-DEVICE SQLITE • ZERO CLOUD TRACKING',
                    style: TidnbTheme.monoStyle(
                      fontSize: 11,
                      color: TidnbColors.mutedText,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BaselineField extends StatelessWidget {
  const _BaselineField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TidnbTheme.monoStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: TidnbColors.offWhite,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: TidnbTheme.monoStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(hintText: hint),
          validator: validator,
        ),
      ],
    );
  }
}
