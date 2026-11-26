# Civic Calm Foundation & Shell — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Land the Civic Calm design foundation and the new citizen shell chrome (ambient, headers, bottom navigation) without changing business flows.

**Architecture:** Add v2 design tokens and components alongside the current system. The citizen shell switches to the v2 ambient, v2 bottom navigation and a v2-styled shared header. All other screens keep their existing content and logic. Phase 1 (Care, SOS, Map) follows in a separate plan.

**Tech Stack:** Flutter, existing `EcTheme`/`EcKit`, Material Icons, current test harness.

**Spec:** `docs/superpowers/specs/2026-11-26-citizen-ui-redesign-design.md`

## Global Constraints

- Keep the emerald/lime brand; introduce Civic Calm values in v2 tokens only.
- Do not change domain models, state APIs, Mapbox, or LGU web.
- Keep four tabs + SOS; labels become **Care / Map / Saved / You**.
- Keep 911/SOS one tap from the shell.
- Keep existing tests green; update only assertions that name the old labels.
- Target 360 and 390 dp; no overflow.
- Reduced motion: no spring overshoot on critical text; chrome transitions are short.
- No generated assets, no new icon family.
- Baseline must be recoverable at the `pre-ui-v2` tag before any UI change.

## Review Focus

- `EcV2SpringCurve` must reach exactly 0 at t=0 and 1 at t=1; a mis-normalised curve makes every transition end short.
- The bottom navigation must keep the SOS action raised and callable when the nav is otherwise idle.
- `BackdropFilter` must not be applied to full-screen content; only the floating nav.
- Header titles must not overflow at 360 dp with a two-line facility name.
- The new ambient must not remove the safety meaning of red/amber/blue status colours.

---

### Task 1: Baseline and branch

**Files:**
- Create/modify: `.gitignore` only if required (already present)
- No product files

**Interfaces:**
- Consumes: current workspace
- Produces: `pre-ui-v2` tag, `ui-v2` branch, clean baseline

- [ ] **Step 1: Initialise the local repository**

Run: `git init`
Expected: `Initialized empty Git repository ...`

- [ ] **Step 2: Create the baseline commit**

Run: `git add -A && git commit -m "chore: baseline before citizen UI v2"`
Expected: commit succeeds; `git status --short` is empty.

- [ ] **Step 3: Tag the baseline**

Run: `git tag pre-ui-v2`
Expected: `git tag --list` includes `pre-ui-v2`.

- [ ] **Step 4: Create the working branch**

Run: `git checkout -b ui-v2`
Expected: `Switched to a new branch 'ui-v2'`.

---

### Task 2: V2 design tokens

**Files:**
- Create: `lib/emergenc/theme/ec_v2_tokens.dart`
- Test: `test/ui_v2_tokens_test.dart`

**Interfaces:**
- Consumes: existing `PlusJakartaSans` and `Inter` families
- Produces: `EcV2Colors`, `EcV2Type`, `EcV2Space`, `EcV2Radius`, `EcV2Shadows`, `EcV2Motion`

- [ ] **Step 1: Write the failing test**

```dart
// test/ui_v2_tokens_test.dart
import 'package:emergenc/emergenc/theme/ec_v2_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('Civic Calm reading colours meet AA on canvas', () {
    expect(_contrast(EcV2Colors.ink, EcV2Colors.canvas), greaterThanOrEqualTo(4.5));
    expect(_contrast(EcV2Colors.muted, EcV2Colors.canvas), greaterThanOrEqualTo(4.5));
    expect(_contrast(EcV2Colors.emerald, EcV2Colors.canvas), greaterThanOrEqualTo(4.5));
  });

  test('type roles use the brand families and a readable body size', () {
    expect(EcV2Type.h1.fontFamily, 'Plus Jakarta Sans');
    expect(EcV2Type.body.fontFamily, 'Inter');
    expect(EcV2Type.body.fontSize, greaterThanOrEqualTo(14));
    expect(EcV2Type.eyebrow.fontSize, greaterThanOrEqualTo(10));
  });
}
```

- [ ] **Step 2: Run it and watch it fail**

Run: `flutter test test/ui_v2_tokens_test.dart`
Expected: FAIL because `ec_v2_tokens.dart` does not exist.

- [ ] **Step 3: Implement the tokens**

Create `EcV2Colors` (canvas `#F5F7F4`, surface `#FFFFFF`, surfaceMuted `#EFF4F0`, ink `#0B1F16`, inkSecondary `#34483C`, muted `#5F7268`, line `#E1E9E3`, emerald `#0A6B3D`, emeraldSoft `#E7F4EC`, lime `#C7F26A`, red `#D92D20`, amber `#B45309`, blue `#1D4ED8`), `EcV2Type` (display 34/38 800, h1 28/32 800, screenTitle 24/29 800, h2 22/27 800, h3 17/23 800, title 15/20 700, body 15/22 500, bodyStrong 15/21 600, caption 12/17 500, label 11/14 700, eyebrow 10.5/13 800 + 1.4 tracking), `EcV2Space` (4,8,12,16,20,24,32,40), `EcV2Radius` (card 20, hero 26, sheet 28, pill 999), `EcV2Shadows` and `EcV2Motion` (spring specs/curve names).

- [ ] **Step 4: Run the test to verify it passes**

Run: `flutter test test/ui_v2_tokens_test.dart`
Expected: PASS.

---

### Task 3: Motion primitives

**Files:**
- Create: `lib/emergenc/widgets/v2/ec_v2_motion.dart`
- Test: `test/ui_v2_motion_test.dart`

**Interfaces:**
- Consumes: `EcV2Motion`
- Produces: `EcV2SpringCurve`, `EcV2Pressable`, `EcV2PageTransitionsBuilder`

- [ ] **Step 1: Write the failing tests**

```dart
test('spring curve starts at zero and ends at one', () {
  const curve = EcV2SpringCurve();
  expect(curve.transform(0), 0);
  expect(curve.transform(1), 1);
});

testWidgets('v2 pressable reports taps', (tester) async {
  var tapped = false;
  await tester.pumpWidget(MaterialApp(
    home: EcV2Pressable(onTap: () => tapped = true, child: const Text('Open')),
  ));
  await tester.tap(find.text('Open'));
  expect(tapped, isTrue);
});
```

- [ ] **Step 2: Run them and watch them fail**

Run: `flutter test test/ui_v2_motion_test.dart`
Expected: FAIL because the class does not exist.

- [ ] **Step 3: Implement the primitives**

`EcV2SpringCurve` normalises a damped spring response so `transform(0)==0` and `transform(1)==1`; `EcV2Pressable` scales to 0.97 on down, springs back on release and calls `EcHaptics.tap()`; `EcV2PageTransitionsBuilder` uses the curve for a 320 ms fade/slide.

- [ ] **Step 4: Run the tests to verify they pass**

Run: `flutter test test/ui_v2_motion_test.dart`
Expected: PASS.

---

### Task 4: V2 ambient, header and bottom navigation

**Files:**
- Create: `lib/emergenc/widgets/v2/ec_v2_ambient.dart`
- Create: `lib/emergenc/widgets/v2/ec_v2_nav.dart`
- Modify: `lib/emergenc/widgets/ec_headers.dart`
- Modify: `lib/emergenc/citizen/citizen_shell.dart`
- Modify: `lib/emergenc/citizen/profile/profile_header.dart` (title `You`)
- Modify: `test/profile_screen_test.dart` (title assertion)
- Test: `test/ui_v2_nav_test.dart`

**Interfaces:**
- Consumes: `EcV2Colors/Type/Motion`, `EcNavDestination` from `ec_kit.dart`
- Produces: `EcV2Ambient`, `EcV2BottomNav`

- [ ] **Step 1: Write the failing nav test**

```dart
testWidgets('v2 nav shows Care, Map, Saved and You, and raises SOS', (tester) async {
  var changed = -1;
  var sos = false;
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: EcV2BottomNav(
        index: 0,
        onChanged: (i) => changed = i,
        onSos: () => sos = true,
        destinations: const [
          EcNavDestination(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Care'),
          EcNavDestination(icon: Icons.map_outlined, activeIcon: Icons.map_rounded, label: 'Map'),
          EcNavDestination(icon: Icons.favorite_border_rounded, activeIcon: Icons.favorite_rounded, label: 'Saved'),
          EcNavDestination(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'You'),
        ],
      ),
    ),
  ));
  expect(find.text('Care'), findsOneWidget);
  expect(find.text('Map'), findsOneWidget);
  expect(find.text('Saved'), findsOneWidget);
  expect(find.text('You'), findsOneWidget);
  expect(find.text('SOS'), findsOneWidget);
  await tester.tap(find.text('You'));
  expect(changed, 3);
  await tester.tap(find.text('SOS'));
  expect(sos, isTrue);
});
```

- [ ] **Step 2: Run it and watch it fail**

Run: `flutter test test/ui_v2_nav_test.dart`
Expected: FAIL because `EcV2BottomNav` does not exist.

- [ ] **Step 3: Implement the V2 chrome**

`EcV2Ambient`: static canvas wash, no animated orbs. `EcV2BottomNav`: 68 dp floating pill, `ClipRRect` + `BackdropFilter` (blur 18), white 0.82 surface, hairline, soft float shadow; active mint capsule with v2 emerald; SOS raised red circle with phone icon and red label. `EcScreenHeader`: use `EcV2Type.eyebrow/screenTitle/caption`, v2 ink/muted/emerald, title size 24. `CitizenShell`: swap `EcAmbient` → `EcV2Ambient`, `EcBottomNav` → `EcV2BottomNav`, labels Care/Map/Saved/You. `ProfileTopBar`: title `You`. Update the profile test assertion.

- [ ] **Step 4: Run the nav test and profile test**

Run: `flutter test test/ui_v2_nav_test.dart test/profile_screen_test.dart`
Expected: PASS.

---

### Task 5: Full verification and device review

**Files:** none
**Interfaces:** none

- [ ] **Step 1: Run analyzer**

Run: `flutter analyze`
Expected: `No issues found!`

- [ ] **Step 2: Run the suite**

Run: `flutter test`
Expected: all tests pass. If any header overflow appears, fix the layout (no text clipping) and rerun.

- [ ] **Step 3: Build and install**

Run: `flutter build apk --release`
Run: `adb devices -l` and install on the connected device.
Expected: install succeeds; app boots into the citizen shell with the new nav and headers.

- [ ] **Step 4: Review screenshots**

Capture Home, Saved and Profile at 720×1612. Confirm: Care/Map/Saved/You labels, raised SOS, readable headers, no overflow. If the direction is wrong, stop and revert:

Run: `git checkout pre-ui-v2`

- [ ] **Step 5: Commit**

```bash
git add lib test
git commit -m "feat(ui): Civic Calm foundation and shell chrome"
```
