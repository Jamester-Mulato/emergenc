# Stage 6 + 7 — SOS Guidance and Citizen Clarity Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans.

**Goal:** Turn SOS 911 into a direct-call plus offline emergency-guidance surface, add CPR guidance and the approved-media/offline-video architecture, and finish the public-information clarity work.

**Architecture:** Emergency guidance is a bundled Dart library (10 categories + CPR) with recognize / do / do-not / tell-responders / visual / call sections, cited sources, and an explicit pending-clinical-review gate. SOS lists the categories and CPR. A media catalogue reads approved `public_media_resources`; the player supports network playback and, on mobile/desktop, verified local downloads with SHA-256. Facility and assistance surfaces state that publication does not guarantee admission, treatment, or benefit approval.

**Spec:** `docs/superpowers/specs/2026-11-30-emergenc-complete-implementation-spec.md` (Parts 6–7)
**Design:** `docs/superpowers/specs/2026-11-30-emergenc-reset-design.md` (§12, §18.9)

## Tasks

1. **Bundled guidance.** Add all ten categories plus CPR, each with A–F content, sources, version, and pending-review status.
2. **SOS surface.** Keep 911 visible; list categories and CPR; show the nearest published ER; no reporting or dispatch.
3. **Guidance pages.** Render recognition, actions, do-nots, responder information, visual demonstration, sources, and a 911 shortcut.
4. **Media registry.** Read approved public media; enforce offline licence, file, checksum, and integrity before local storage.
5. **Offline player.** Play downloaded/local media or an authorized network URL; show title, organization, category, language, duration, review date, source, and offline state.
6. **Public clarity.** Show last verified/source dates, “not published” values, and non-guarantee disclaimers.
7. **Verification.** Backend suite, `flutter analyze`, `flutter test`, `flutter build web`.

## Gates

- Written guidance stays marked `pendingMedicalReview` until the City Health Officer approves it.
- No video ships without an approved source, licence, and file.
- No application processing, dispatch, tracking, or case workflow.
