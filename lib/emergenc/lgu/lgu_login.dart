import 'package:flutter/material.dart';

import '../data/healthcare_data.dart';
import '../data/repository.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../theme/ec_tokens.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart' show EcBrand, EcButton;

/// Exactly two LGU login types: a City Health Office officer, and a facility
/// operator scoped to one facility. There is no third role.
class LguLoginScreen extends StatefulWidget {
  const LguLoginScreen({super.key});

  @override
  State<LguLoginScreen> createState() => _LguLoginScreenState();
}

class _LguLoginScreenState extends State<LguLoginScreen> {
  EcLguRole _role = EcLguRole.choOfficer;
  String? _facilityId;
  final _phone = TextEditingController();
  final _code = TextEditingController();
  List<FacilityRecord> _facilities = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await healthcareRepository.facilities();
    if (!mounted) return;
    setState(() {
      _facilities = list
          .where((f) => f.operatorActive || f.publication != PublicationState.archived)
          .toList();
      _facilityId ??= _facilities.isNotEmpty ? _facilities.first.id : null;
    });
  }

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const EcBrand(compact: false, showSubtitle: true),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: state.showCitizen,
                            icon: const Icon(Icons.smartphone_rounded, size: 16),
                            label: const Text('Citizen app'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Text(
                        'Verified information starts here.',
                        style: EcTheme.display.copyWith(fontSize: 30),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'The City Health Office verifies and publishes healthcare '
                        'information. Facility operators keep their own operational '
                        'status current. EmergenC does not dispatch or track responders.',
                        style: EcTheme.body.copyWith(fontSize: 12.5),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _roleCard(
                              role: EcLguRole.choOfficer,
                              icon: Icons.account_balance_rounded,
                              title: 'City Health Office officer',
                              body:
                                  'Facilities, assistance programmes, verification, '
                                  'publication and app composition.',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _roleCard(
                              role: EcLguRole.facilityOperator,
                              icon: Icons.local_hospital_rounded,
                              title: 'Facility operator',
                              body:
                                  'One facility. ER status, admissions, ambulance '
                                  'availability, hours and public notes.',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      LguLoginPanel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _role == EcLguRole.choOfficer
                                  ? 'City Health Office sign in'
                                  : 'Facility operator sign in',
                              style: EcTheme.h3,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _role == EcLguRole.choOfficer
                                  ? 'Access to all published facilities, programmes and settings.'
                                  : 'Access is limited to the facility linked to this account.',
                              style: EcTheme.caption,
                            ),
                            const SizedBox(height: 14),
                            if (_role == EcLguRole.facilityOperator) ...[
                              DropdownButtonFormField<String>(
                                initialValue: _facilityId,
                                items: [
                                  for (final facility in _facilities)
                                    DropdownMenuItem(
                                      value: facility.id,
                                      child: Text(
                                        facility.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (value) =>
                                    setState(() => _facilityId = value),
                                decoration: const InputDecoration(
                                  labelText: 'Facility',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            TextField(
                              controller: _phone,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Mobile number',
                                hintText: '+63 9•• ••• ••••',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _code,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'One-time code',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 14),
                            EcButton(
                              label: 'Continue',
                              icon: Icons.arrow_forward_rounded,
                              height: 48,
                              onPressed: () => state.signInLgu(
                                _role,
                                facilityId: _facilityId,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Sample build: credentials are not checked. Phone OTP '
                              'and role authorisation are enforced by Supabase before '
                              'this screen ships.',
                              style: EcTheme.tiny.copyWith(fontSize: 9.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleCard({
    required EcLguRole role,
    required IconData icon,
    required String title,
    required String body,
  }) {
    final selected = _role == role;
    return EcPressable(
      onTap: () => setState(() => _role = role),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? EcColors.mint : Colors.white,
          borderRadius: BorderRadius.circular(EcRadius.lg),
          border: Border.all(
            color: selected ? EcColors.emerald500 : EcColors.hairline,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: selected ? EcColors.emerald700 : EcColors.surface2,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: selected ? Colors.white : EcColors.emerald700,
                  ),
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 18,
                  color: selected ? EcColors.emerald700 : EcColors.muted,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 12.5)),
            const SizedBox(height: 3),
            Text(body, style: EcTheme.tiny.copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class LguLoginPanel extends StatelessWidget {
  const LguLoginPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: child,
    );
  }
}
