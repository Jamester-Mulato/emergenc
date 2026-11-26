import 'package:flutter/material.dart';

import '../models/ec_models.dart';
import '../state/ec_app_state.dart';
import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../widgets/ec_widgets.dart';

class LguLoginScreen extends StatefulWidget {
  const LguLoginScreen({super.key});

  @override
  State<LguLoginScreen> createState() => _LguLoginScreenState();
}

class _LguLoginScreenState extends State<LguLoginScreen> {
  EcRole _role = EcRole.bfp;

  @override
  Widget build(BuildContext context) {
    final state = EcScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return _mobileLogin(context, state, constraints);
        }
        return Scaffold(
          backgroundColor: Colors.white,
          body: Row(
            children: [
              Expanded(
                flex: 11,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF0B4F2D),
                        Color(0xFF073820),
                        Color(0xFF04230F),
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(right: -150, top: -170, child: _ring(520, .2)),
                      Positioned(right: -60, top: -80, child: _ring(360, .14)),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(48, 40, 48, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const EcBrand(onDark: true, showSubtitle: true),
                            const SizedBox(height: 74),
                            const Text(
                              'The right report\nreaches the\nright office.',
                              style: TextStyle(
                                fontFamily: EcTheme.headingFamily,
                                fontSize: 36,
                                height: 1.06,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.6,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Receive, acknowledge, and coordinate citizen emergency reports across clusters, barangays, and response offices.',
                              style: TextStyle(
                                fontFamily: EcTheme.bodyFamily,
                                fontSize: 12,
                                height: 1.6,
                                color: Color(0xFFB8DCC7),
                              ),
                            ),
                            const SizedBox(height: 30),
                            const _Feature(
                              icon: Icons.alt_route_rounded,
                              title: 'Cluster routing',
                              body: 'Primary, supporting, and backup offices on every report.',
                            ),
                            const _Feature(
                              icon: Icons.schedule_rounded,
                              title: 'Unacknowledged timers',
                              body: 'Automatic escalation when a desk misses its window.',
                            ),
                            const _Feature(
                              icon: Icons.lock_outline_rounded,
                              title: 'Restricted welfare cases',
                              body: 'CSWDO and PNP WCPD-only access, logged and audited.',
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.only(top: 14),
                              decoration: const BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: Color(0x22FFFFFF)),
                                ),
                              ),
                              child: const Text(
                                'EmergenC supports 911; it does not replace it.\nDesign preview · Cabadbaran City · sample data only.',
                                style: TextStyle(
                                  fontFamily: EcTheme.bodyFamily,
                                  fontSize: 8.5,
                                  height: 1.55,
                                  color: Color(0xFF9EC7AE),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 9,
                child: Container(
                  color: const Color(0xFFFBFDFC),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 64,
                    vertical: 44,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 30),
                        Text('Sign in', style: EcTheme.h1),
                        const SizedBox(height: 3),
                        Text(
                          'Choose your role. Access is scoped to your office and cluster.',
                          style: EcTheme.small.copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: 20),
                        const EcFieldLabel('Work email', top: 0),
                        const TextField(
                          decoration: InputDecoration(
                            hintText: 'name@cabadbaran.gov.ph',
                          ),
                        ),
                        const EcFieldLabel('Password'),
                        const TextField(
                          obscureText: true,
                          decoration: InputDecoration(hintText: '••••••••'),
                        ),
                        const EcFieldLabel('Sign in as'),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final role in const [
                              EcRole.bfp,
                              EcRole.eoc,
                              EcRole.admin,
                              EcRole.barangay,
                            ])
                              InkWell(
                                borderRadius: BorderRadius.circular(7),
                                onTap: () => setState(() => _role = role),
                                child: Container(
                                  width: 175,
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _role == role
                                        ? EcColors.emerald50
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(7),
                                    border: Border.all(
                                      color: _role == role
                                          ? EcColors.emerald500
                                          : EcColors.line,
                                      width: _role == role ? 1.2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: _role == role
                                              ? Colors.white
                                              : EcColors.canvasAlt,
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                        child: Icon(
                                          switch (role) {
                                            EcRole.bfp =>
                                              Icons
                                                  .local_fire_department_rounded,
                                            EcRole.eoc => Icons.radar_rounded,
                                            EcRole.admin => Icons.tune_rounded,
                                            _ => Icons.groups_rounded,
                                          },
                                          size: 12,
                                          color: EcColors.emerald700,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              switch (role) {
                                                EcRole.bfp => 'Office staff',
                                                EcRole.eoc => 'Command Center',
                                                EcRole.admin => 'LGU Admin',
                                                _ => 'Barangay',
                                              },
                                              style: EcTheme.smallStrong
                                                  .copyWith(fontSize: 8),
                                            ),
                                            Text(
                                              switch (role) {
                                                EcRole.bfp =>
                                                  'BFP · own reports',
                                                EcRole.eoc =>
                                                  'All clusters · EOC',
                                                EcRole.admin =>
                                                  'Offices & routing',
                                                _ => 'Lite inbox · field',
                                              },
                                              style: EcTheme.tiny.copyWith(
                                                fontSize: 6.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        EcButton(
                          label: 'Sign in to workspace',
                          icon: Icons.logout_rounded,
                          onPressed: () {
                            state.signInLgu(_role);
                            ecSnack(
                              context,
                              'Signed in as ${_role.label} (demo).',
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: EcColors.canvasAlt,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: EcColors.line),
                          ),
                          child: const Text(
                            'Preview note: no credentials are checked and no account is created. In production, access would be issued by the LGU Admin.',
                            style: TextStyle(
                              fontFamily: EcTheme.bodyFamily,
                              fontSize: 8,
                              height: 1.45,
                              color: EcColors.muted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          'Data owned by the LGU · hosted in the Philippines · retention [set by LGU]\nEmergenC supports 911; it does not replace it.',
                          textAlign: TextAlign.center,
                          style: EcTheme.tiny.copyWith(fontSize: 7.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _mobileLogin(
    BuildContext context,
    EcAppState state,
    BoxConstraints constraints,
  ) {
    final cardWidth = (constraints.maxWidth - 44 - 6) / 2;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
          children: [
            Row(
              children: [
                const EcBrand(showSubtitle: true),
                const Spacer(),
                TextButton(
                  onPressed: state.showCitizen,
                  child: const Text('Citizen app'),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text('LGU workspace', style: EcTheme.h1.copyWith(fontSize: 27)),
            const SizedBox(height: 4),
            Text(
              'Choose a sample role. Access is scoped to that office and cluster.',
              style: EcTheme.small.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final role in const [
                  EcRole.bfp,
                  EcRole.eoc,
                  EcRole.admin,
                  EcRole.barangay,
                ])
                  SizedBox(
                    width: cardWidth,
                    child: _MobileRoleCard(
                      role: role,
                      selected: _role == role,
                      onTap: () => setState(() => _role = role),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            EcButton(
              label: 'Sign in to workspace',
              icon: Icons.login_rounded,
              onPressed: () {
                state.signInLgu(_role);
                ecSnack(context, 'Signed in as ${_role.label} (demo).');
              },
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: EcColors.canvasAlt,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: EcColors.line),
              ),
              child: const Text(
                'Preview note: no credentials are checked and no account is created. '
                'In production, access would be issued by the LGU Admin.',
                style: TextStyle(
                  fontFamily: EcTheme.bodyFamily,
                  fontSize: 9,
                  height: 1.45,
                  color: EcColors.muted,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Data owned by the LGU · sample build · 911 remains the first line.',
              textAlign: TextAlign.center,
              style: EcTheme.tiny.copyWith(fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ring(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: opacity)),
      ),
    );
  }
}

class _MobileRoleCard extends StatelessWidget {
  const _MobileRoleCard({
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final EcRole role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald50 : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? EcColors.emerald500 : EcColors.line,
            width: selected ? 1.3 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              switch (role) {
                EcRole.bfp => Icons.local_fire_department_rounded,
                EcRole.eoc => Icons.radar_rounded,
                EcRole.admin => Icons.tune_rounded,
                EcRole.cswdo => Icons.volunteer_activism_rounded,
                _ => Icons.groups_rounded,
              },
              size: 17,
              color: selected ? EcColors.emerald700 : EcColors.muted,
            ),
            const SizedBox(height: 7),
            Text(
              switch (role) {
                EcRole.bfp => 'Office staff',
                EcRole.eoc => 'Command Center',
                EcRole.admin => 'LGU Admin',
                EcRole.cswdo => 'CSWDO',
                _ => 'Barangay',
              },
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.smallStrong.copyWith(fontSize: 10),
            ),
            const SizedBox(height: 1),
            Text(
              switch (role) {
                EcRole.bfp => 'BFP · own reports',
                EcRole.eoc => 'All clusters · EOC',
                EcRole.admin => 'Offices & routing',
                EcRole.cswdo => 'Welfare desk',
                _ => 'Lite inbox · field',
              },
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EcTheme.tiny.copyWith(fontSize: 8.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: Colors.white.withValues(alpha: .14)),
            ),
            child: Icon(icon, size: 13, color: EcColors.emerald300),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  body,
                  style: const TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 8.5,
                    height: 1.4,
                    color: Color(0xFF9EC7AE),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
