import 'package:flutter/material.dart';

import '../theme/ec_colors.dart';
import '../theme/ec_theme.dart';
import '../widgets/ec_kit.dart';
import '../widgets/ec_widgets.dart';
import 'lgu_controller.dart';

class LguLoginScreen extends StatefulWidget {
  const LguLoginScreen({super.key});

  @override
  State<LguLoginScreen> createState() => _LguLoginScreenState();
}

class _LguLoginScreenState extends State<LguLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;
  bool _loadedDefaults = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedDefaults) {
      if (LguScope.of(context).isDemo) {
        _email.text = 'cho@emergenc.local';
        _password.text = 'demo1234';
      }
      _loadedDefaults = true;
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final controller = LguScope.of(context);
    try {
      await controller.signIn(_email.text.trim(), _password.text);
    } catch (_) {
      // The controller exposes the message.
    }
  }

  Future<void> _quickSignIn(String email) async {
    _email.text = email;
    _password.text = 'demo1234';
    await _signIn();
  }

  @override
  Widget build(BuildContext context) {
    final controller = LguScope.of(context);
    final demo = controller.isDemo;
    return Scaffold(
      backgroundColor: EcColors.bg,
      body: Stack(
        children: [
          const Positioned.fill(child: EcAmbient()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 760;
                      final form = _form(controller, demo);
                      final intro = _intro(controller, demo);
                      return wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: intro),
                                const SizedBox(width: 26),
                                SizedBox(width: 410, child: form),
                              ],
                            )
                          : Column(
                              children: [
                                intro,
                                const SizedBox(height: 22),
                                form,
                              ],
                            );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _intro(LguController controller, bool demo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EcBrand(compact: false, showSubtitle: true),
        const SizedBox(height: 28),
        Text(
          'Verified information starts here.',
          style: EcTheme.display.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 8),
        Text(
          'The City Health Office discovers, verifies, and publishes healthcare '
          'facilities and assistance programmes. Facility operators keep their '
          'own operational information current.',
          style: EcTheme.body.copyWith(fontSize: 13, height: 1.55),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            EcPill(
              label: demo ? 'Local demo session' : 'Hosted Supabase session',
              icon: demo ? Icons.science_outlined : Icons.cloud_done_outlined,
              color: demo ? EcColors.amber800 : EcColors.emerald700,
              soft: demo ? EcColors.amberSoft : EcColors.mint,
            ),
            const EcPill(
              label: 'No dispatch or case management',
              icon: Icons.block_rounded,
              color: EcColors.muted,
              soft: EcColors.canvasAlt,
            ),
          ],
        ),
        if (demo) ...[
          const SizedBox(height: 18),
          EcBanner(
            kind: EcBannerKind.warn,
            icon: Icons.info_outline_rounded,
            child: Text(
              'This build is not connected to a live LGU database. Demo changes '
              'stay on this device. Approvals and publications made here are '
              'labelled as demo records.',
              style: EcTheme.small.copyWith(height: 1.5),
            ),
          ),
        ],
      ],
    );
  }

  Widget _form(LguController controller, bool demo) {
    return EcCard(
      padding: const EdgeInsets.all(22),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('LGU sign in', style: EcTheme.h2),
          const SizedBox(height: 4),
          Text(
            demo
                ? 'Use a demo account or type your own local credentials.'
                : 'Use your City Health Office email and password.',
            style: EcTheme.small,
          ),
          const SizedBox(height: 18),
          EcFieldLabel('Email'),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: _decoration('officer@cabadbaran.gov.ph'),
          ),
          EcFieldLabel('Password'),
          TextField(
            controller: _password,
            obscureText: !_showPassword,
            onSubmitted: (_) => _signIn(),
            decoration: _decoration('Password').copyWith(
              suffixIcon: IconButton(
                tooltip: _showPassword ? 'Hide password' : 'Show password',
                onPressed: () =>
                    setState(() => _showPassword = !_showPassword),
                icon: Icon(
                  _showPassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  size: 18,
                ),
              ),
            ),
          ),
          if (controller.error != null) ...[
            const SizedBox(height: 12),
            EcBanner(
              kind: EcBannerKind.danger,
              icon: Icons.error_outline_rounded,
              child: Text(controller.error!, style: EcTheme.small),
            ),
          ],
          const SizedBox(height: 18),
          EcButton(
            label: controller.busy ? 'Signing in…' : 'Sign in',
            icon: Icons.login_rounded,
            height: 50,
            onPressed: controller.busy ? null : _signIn,
          ),
          if (demo) ...[
            const SizedBox(height: 14),
            Text('Demo accounts', style: EcTheme.h3.copyWith(fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: EcButton(
                    label: 'CHO officer',
                    icon: Icons.account_balance_rounded,
                    style: EcButtonStyle.secondary,
                    height: 42,
                    fontSize: 11.5,
                    onPressed: controller.busy
                        ? null
                        : () => _quickSignIn('cho@emergenc.local'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: EcButton(
                    label: 'Operator',
                    icon: Icons.local_hospital_rounded,
                    style: EcButtonStyle.secondary,
                    height: 42,
                    fontSize: 11.5,
                    onPressed: controller.busy
                        ? null
                        : () => _quickSignIn('operator@emergenc.local'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Both demo accounts use password demo1234.',
              style: EcTheme.tiny.copyWith(fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: EcColors.surface2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EcColors.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EcColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EcColors.emerald500, width: 1.4),
      ),
    );
  }
}
