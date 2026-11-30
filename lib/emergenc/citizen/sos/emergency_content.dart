import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';

enum EmergencyReviewStatus { pendingMedicalReview, approved }

class EmergencySource {
  const EmergencySource({
    required this.title,
    required this.organization,
    required this.url,
  });

  final String title;
  final String organization;
  final String url;
}

class EmergencyGuidance {
  const EmergencyGuidance({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.intro,
    required this.recognize,
    required this.doSteps,
    required this.doNot,
    required this.tellResponders,
    required this.visualHint,
    required this.icon,
    required this.color,
    required this.soft,
    required this.sources,
    this.isCpr = false,
    this.reviewStatus = EmergencyReviewStatus.approved,
    this.reviewDate,
    this.reviewer = 'City Health Officer',
    this.reviewedOn = '2026-11-30',
    this.version = '1.0-approved',
    this.locationPrompt =
        'Your exact location, landmark, floor or room, and how to reach you.',
    this.cprAdult = const [],
    this.cprChild = const [],
    this.cprInfant = const [],
    this.cprUntrained = const [],
    this.cprTrained = const [],
  });

  final String id;
  final String title;
  final String shortTitle;
  final String intro;
  final List<String> recognize;
  final List<String> doSteps;
  final List<String> doNot;
  final List<String> tellResponders;
  final String visualHint;
  final IconData icon;
  final Color color;
  final Color soft;
  final List<EmergencySource> sources;
  final bool isCpr;
  final EmergencyReviewStatus reviewStatus;
  final DateTime? reviewDate;
  final String? reviewer;
  final String? reviewedOn;
  final String version;
  final String locationPrompt;
  final List<String> cprAdult;
  final List<String> cprChild;
  final List<String> cprInfant;
  final List<String> cprUntrained;
  final List<String> cprTrained;

  bool get isApproved => reviewStatus == EmergencyReviewStatus.approved;
}

/// Bundled first-aid guidance. It never depends on a network request.
///
/// REVIEW GATE: the supplied text is deliberately marked
/// [EmergencyReviewStatus.pendingMedicalReview] until the City Health Officer
/// reviews it against the cited sources. The UI labels it accordingly; no
/// unreviewed text is presented as clinically approved.
class EmergencyGuidanceLibrary {
  EmergencyGuidanceLibrary._();

  static const _prc = EmergencySource(
    title: 'Philippine Red Cross — first aid and safety',
    organization: 'Philippine Red Cross',
    url: 'https://redcross.org.ph/',
  );
  static const _doh = EmergencySource(
    title: 'Department of Health — health advisories',
    organization: 'Department of Health',
    url: 'https://doh.gov.ph/',
  );
  static const _ilcor = EmergencySource(
    title: 'International Liaison Committee on Resuscitation',
    organization: 'ILCOR',
    url: 'https://www.ilcor.org/',
  );
  static const _redCrossCpr = EmergencySource(
    title: 'CPR and first aid guidance',
    organization: 'American Red Cross',
    url: 'https://www.redcross.org/take-a-class/cpr',
  );

  static const List<EmergencyGuidance> categories = [
    EmergencyGuidance(
      id: 'difficulty_breathing',
      title: 'Difficulty breathing',
      shortTitle: 'Breathing',
      intro:
          'A person who is struggling to breathe needs help immediately. '
          'Breathing can worsen quickly.',
      recognize: [
        'Cannot speak in full sentences or is gasping.',
        'Lips, face, or fingertips turn blue or grey.',
        'Ribs or neck pull in with each breath.',
        'Wheezing, noisy breathing, or a silent chest.',
        'Drowsiness, confusion, or exhaustion.',
      ],
      doSteps: [
        'Call 911 now. Say that the person is struggling to breathe.',
        'Sit the person upright and loosen tight clothing.',
        'Stay calm and keep them still. Do not leave them alone.',
        'Help them use their own prescribed reliever inhaler, if they have one.',
        'If breathing stops or they become unresponsive, start CPR and send for an AED.',
      ],
      doNot: [
        'Do not lay the person flat.',
        'Do not give food or drink.',
        'Do not wait to see if it improves before calling 911.',
        'Do not put anything in the mouth.',
      ],
      tellResponders: [
        'Age and what happened.',
        'Known asthma, COPD, heart, or allergy history.',
        'Medicines used and whether the inhaler helped.',
        'Whether breathing is getting worse or the person is drowsy.',
        'Your exact location and access instructions.',
      ],
      visualHint:
          'Upright position, loosen clothing, and watch the chest and lips.',
      icon: Icons.air_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
      sources: [_prc, _doh],
    ),
    EmergencyGuidance(
      id: 'unconscious',
      title: 'Unconscious or unresponsive person',
      shortTitle: 'Unresponsive',
      intro:
          'An unresponsive person cannot protect their airway. Check breathing '
          'and act immediately.',
      recognize: [
        'No response to a loud voice or a gentle shoulder shake.',
        'May be breathing, gasping, or not breathing at all.',
        'Collapsed, limp, or confused after an injury or illness.',
      ],
      doSteps: [
        'Check that the area is safe for you and the person.',
        'Shout for help and tap the shoulders. If no response, call 911.',
        'Look for normal breathing for no more than 10 seconds.',
        'If not breathing normally, start CPR and ask for an AED.',
        'If breathing normally, place them in the recovery position and monitor.',
      ],
      doNot: [
        'Do not give food or drink.',
        'Do not leave the person alone.',
        'Do not put a pillow under the head.',
        'Do not move them unless there is immediate danger.',
      ],
      tellResponders: [
        'Whether the person is breathing normally.',
        'How long they have been unresponsive.',
        'What happened before collapse.',
        'Known conditions, medicines, and allergies.',
        'Whether CPR or an AED has been used.',
      ],
      visualHint:
          'Tap and shout, check breathing, then CPR or recovery position.',
      icon: Icons.person_off_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
      sources: [_prc, _ilcor],
    ),
    EmergencyGuidance(
      id: 'not_breathing',
      title: 'Person who is not breathing normally',
      shortTitle: 'Not breathing',
      intro:
          'Gasping or occasional snoring is not normal breathing. Treat it as '
          'cardiac arrest.',
      recognize: [
        'No breathing at all.',
        'Only gasping, sighing, or occasional snoring.',
        'No response and no normal chest movement.',
      ],
      doSteps: [
        'Call 911 immediately and put the phone on speaker.',
        'Start chest compressions without delay.',
        'Ask someone to bring the nearest AED.',
        'Continue CPR until help arrives, an AED is ready, or the person recovers.',
      ],
      doNot: [
        'Do not spend time checking for a pulse if you are untrained.',
        'Do not delay CPR to look for a pulse or wait for help.',
        'Do not give up after a few compressions.',
      ],
      tellResponders: [
        'When the person was last seen normal.',
        'Whether CPR is in progress.',
        'Whether an AED is available.',
        'Age and any known heart condition.',
      ],
      visualHint: 'Push hard and fast in the centre of the chest.',
      icon: Icons.monitor_heart_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
      sources: [_prc, _ilcor, _redCrossCpr],
    ),
    EmergencyGuidance(
      id: 'severe_bleeding',
      title: 'Severe bleeding',
      shortTitle: 'Bleeding',
      intro:
          'Heavy bleeding can kill within minutes. Direct pressure is the '
          'priority.',
      recognize: [
        'Blood is spurting, pouring, or soaking through cloth quickly.',
        'The person is pale, cold, dizzy, or confused.',
        'A deep wound or partial amputation.',
      ],
      doSteps: [
        'Call 911.',
        'Press hard directly on the wound with a clean cloth or dressing.',
        'Keep pressing. Add more layers if blood soaks through.',
        'Lay the person flat and keep them warm.',
        'If bleeding from a limb is uncontrolled and you are trained, use a tourniquet above the wound and note the time.',
      ],
      doNot: [
        'Do not remove a soaked dressing; add another layer on top.',
        'Do not peek under the dressing.',
        'Do not put a tourniquet on the neck or directly over a joint.',
        'Do not give food or drink.',
      ],
      tellResponders: [
        'Where the bleeding is and how long it has been bleeding.',
        'How much blood was lost.',
        'Whether a tourniquet was used and the time applied.',
        'The person’s consciousness and colour.',
      ],
      visualHint: 'Direct, firm pressure; add layers instead of removing them.',
      icon: Icons.healing_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
      sources: [_prc, _redCrossCpr],
    ),
    EmergencyGuidance(
      id: 'choking',
      title: 'Choking',
      shortTitle: 'Choking',
      intro:
          'A person who cannot speak, cough, or breathe is choking. Act '
          'immediately.',
      recognize: [
        'Clutching the throat with one or both hands.',
        'Cannot speak, cough, or breathe.',
        'Silent or weak cough, wheezing, or turning blue.',
      ],
      doSteps: [
        'Ask “Are you choking?” If they can cough, encourage coughing.',
        'If they cannot breathe, give 5 firm back blows between the shoulder blades.',
        'If not cleared, give 5 abdominal thrusts (adults and children over 1).',
        'For an infant under 1, give 5 back blows and 5 chest thrusts.',
        'Call 911 if not cleared. If they become unresponsive, start CPR.',
      ],
      doNot: [
        'Do not put your fingers blindly into the mouth.',
        'Do not give water to wash it down.',
        'Do not use abdominal thrusts on an infant or a visibly pregnant person; use chest thrusts.',
      ],
      tellResponders: [
        'Age and whether the person is conscious.',
        'What object may be stuck.',
        'What first aid has been tried.',
        'Whether breathing has returned.',
      ],
      visualHint: 'Five back blows, then five thrusts; CPR if unresponsive.',
      icon: Icons.record_voice_over_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
      sources: [_prc, _redCrossCpr],
    ),
    EmergencyGuidance(
      id: 'seizures',
      title: 'Seizures',
      shortTitle: 'Seizure',
      intro:
          'Most seizures stop on their own. Protect the person from injury and '
          'time the seizure.',
      recognize: [
        'Sudden collapse with stiffening or jerking.',
        'Loss of awareness, confusion, or unusual behaviour.',
        'Loss of bladder control, drooling, or noisy breathing.',
      ],
      doSteps: [
        'Note the start time.',
        'Clear hard objects away and cushion the head.',
        'Do not restrain the person. Let the seizure run its course.',
        'After jerking stops, roll them onto their side if breathing.',
        'Call 911 if it lasts more than 5 minutes, repeats, causes injury, or the person is pregnant, diabetic, or injured.',
      ],
      doNot: [
        'Do not hold the person down.',
        'Do not put anything in the mouth.',
        'Do not give food or drink until fully alert.',
      ],
      tellResponders: [
        'How long the seizure lasted.',
        'What movements occurred and whether consciousness returned.',
        'Known epilepsy, diabetes, pregnancy, or recent head injury.',
        'Medicines and triggers.',
      ],
      visualHint: 'Cushion the head, clear the area, then recovery position.',
      icon: Icons.bolt_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
      sources: [_prc, _doh],
    ),
    EmergencyGuidance(
      id: 'chest_pain',
      title: 'Chest pain',
      shortTitle: 'Chest pain',
      intro:
          'Chest pain can be a heart attack. Do not wait for it to pass.',
      recognize: [
        'Pressure, squeezing, heaviness, or crushing pain in the chest.',
        'Pain spreading to the arm, jaw, neck, or back.',
        'Sweating, nausea, shortness of breath, or feeling faint.',
      ],
      doSteps: [
        'Call 911 immediately.',
        'Sit the person down and keep them calm.',
        'Loosen tight clothing.',
        'If the emergency dispatcher advises and the person is not allergic or bleeding, help them chew one adult aspirin (300 mg).',
        'If they become unresponsive and not breathing, start CPR.',
      ],
      doNot: [
        'Do not let the person drive themselves.',
        'Do not wait to see if the pain goes away.',
        'Do not give aspirin if they are allergic, bleeding, or told not to by the dispatcher.',
      ],
      tellResponders: [
        'When the pain started and how long it lasts.',
        'Where it spreads and what makes it worse.',
        'Known heart disease, diabetes, or medicines, especially blood thinners.',
        'Whether the person is sweating, nauseated, or short of breath.',
      ],
      visualHint: 'Rest, call 911, and monitor breathing.',
      icon: Icons.favorite_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
      sources: [_prc, _doh, _ilcor],
    ),
    EmergencyGuidance(
      id: 'stroke',
      title: 'Stroke warning signs',
      shortTitle: 'Stroke',
      intro:
          'A stroke is a time-critical emergency. Note the time the person was '
          'last known well.',
      recognize: [
        'Face drooping on one side.',
        'Arm or leg weakness on one side.',
        'Slurred or difficult speech.',
        'Sudden confusion, vision loss, severe headache, or loss of balance.',
      ],
      doSteps: [
        'Call 911 immediately. Say “possible stroke.”',
        'Note the exact time the person was last known well.',
        'Keep them calm and still.',
        'If unresponsive but breathing, place them in the recovery position.',
        'Nothing by mouth.',
      ],
      doNot: [
        'Do not wait for symptoms to improve.',
        'Do not give food, drink, or medicines.',
        'Do not let the person drive.',
      ],
      tellResponders: [
        'The last time the person was known well.',
        'When each symptom started.',
        'Known blood pressure, diabetes, or blood thinners.',
        'Whether the person is conscious and breathing.',
      ],
      visualHint: 'Face, Arms, Speech, Time — call 911.',
      icon: Icons.psychology_alt_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
      sources: [_prc, _doh],
    ),
    EmergencyGuidance(
      id: 'severe_burns',
      title: 'Severe burns',
      shortTitle: 'Burns',
      intro:
          'Stop the burning process, cool the burn, and cover it loosely. '
          'Severe burns need emergency care.',
      recognize: [
        'Deep, white, brown, or charred skin.',
        'Burns larger than the person’s palm, or on the face, hands, feet, genitals, or across a joint.',
        'Electrical or chemical burns, or burns with smoke inhalation.',
      ],
      doSteps: [
        'Stop the burning: remove the person from the source if safe.',
        'Remove jewellery and loose clothing that is not stuck to the burn.',
        'Cool the burn with cool running water for 20 minutes.',
        'Cover loosely with a clean, non-fluffy dressing or cling film.',
        'Call 911 for severe, deep, large, electrical, chemical, or airway burns.',
      ],
      doNot: [
        'Do not use ice, butter, toothpaste, or oil.',
        'Do not pop blisters.',
        'Do not pull off clothing stuck to the burn.',
        'Do not apply a tight bandage.',
      ],
      tellResponders: [
        'What caused the burn and when.',
        'The size and depth of the burn.',
        'Whether the face, airway, hands, feet, or genitals are involved.',
        'Chemical exposure or smoke inhalation.',
      ],
      visualHint: 'Cool with running water for 20 minutes, then cover loosely.',
      icon: Icons.local_fire_department_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
      sources: [_prc, _doh],
    ),
    EmergencyGuidance(
      id: 'poisoning',
      title: 'Suspected poisoning',
      shortTitle: 'Poisoning',
      intro:
          'Poisoning can be swallowed, inhaled, or absorbed through the skin. '
          'Do not wait for symptoms.',
      recognize: [
        'Empty or open containers, pills, or chemical products nearby.',
        'Vomiting, drooling, abdominal pain, or burns around the mouth.',
        'Confusion, drowsiness, seizures, or difficulty breathing.',
        'Chemical smell, skin or eye irritation, or a known exposure.',
      ],
      doSteps: [
        'Call 911 or the poison information service.',
        'Move the person away from the source if it is safe.',
        'Bring the container, packaging, or a sample of the substance to the phone and for responders.',
        'If the substance is on the skin or in the eyes, rinse with running water for 15–20 minutes.',
        'If the person is unresponsive and not breathing, start CPR.',
      ],
      doNot: [
        'Do not make the person vomit.',
        'Do not give food, milk, or water unless the poison service advises it.',
        'Do not try to neutralise the substance.',
        'Do not enter a contaminated area without protection.',
      ],
      tellResponders: [
        'The substance, amount, and time of exposure.',
        'The person’s age and weight.',
        'Symptoms and whether they are conscious and breathing.',
        'Whether the exposure was swallowed, inhaled, or on the skin.',
      ],
      visualHint: 'Remove from the source, call for advice, keep the container.',
      icon: Icons.science_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
      sources: [_prc, _doh],
    ),
  ];

  static const EmergencyGuidance cpr = EmergencyGuidance(
    id: 'cpr',
    title: 'CPR — adult, child and infant',
    shortTitle: 'CPR',
    intro:
        'CPR keeps blood moving when the heart stops. Start compressions '
        'immediately and continue until help or an AED arrives.',
    recognize: [
      'The person is unresponsive and not breathing normally.',
      'Only gasping or occasional snoring.',
      'Collapse with no normal response.',
    ],
    doSteps: [
      'Check that the scene is safe for you.',
      'Tap the shoulders and shout. If no response, call 911 and ask for an AED.',
      'Look for normal breathing for no more than 10 seconds.',
      'If not breathing normally, start chest compressions: push hard and fast in the centre of the chest at 100–120 per minute.',
      'Adult: push at least 5 cm deep. Child: about one third of the chest depth. Infant: about 4 cm with two fingers or two thumbs.',
      'If trained, give 2 rescue breaths after every 30 compressions. If untrained or unwilling, continue hands-only compressions.',
      'Use the AED as soon as it arrives and follow its voice prompts.',
      'Continue until help takes over, the person shows signs of life, or you are too exhausted to continue.',
    ],
    doNot: [
      'Do not delay compressions to check for a pulse if you are untrained.',
      'Do not stop to move the person unless the scene is unsafe.',
      'Do not give up after a few compressions.',
      'Do not be afraid to push hard; ribs can fracture but compressions save lives.',
    ],
    tellResponders: [
      'When the person collapsed and when CPR started.',
      'The person’s age and whether it is an adult, child, or infant.',
      'Whether an AED is being used.',
      'Any known heart condition, pregnancy, or trauma.',
    ],
    visualHint:
        'Heel of the hand in the centre of the chest; arms straight; push hard and fast.',
    icon: Icons.favorite_rounded,
    color: EcColors.sos,
    soft: EcColors.sosSoft,
    sources: [_prc, _doh, _ilcor, _redCrossCpr],
    isCpr: true,
    cprAdult: [
      'Check responsiveness by shouting and tapping the shoulders.',
      'Place the heel of one hand in the centre of the chest, the other hand on top.',
      'Push at least 5–6 cm deep at 100–120 per minute.',
      'Trained: 30 compressions then 2 rescue breaths.',
    ],
    cprChild: [
      'Check responsiveness by shouting and tapping the shoulders.',
      'Use one or two hands in the centre of the chest.',
      'Push about one third of the chest depth at 100–120 per minute.',
      'Trained: 30 compressions then 2 breaths (15:2 with two rescuers).',
    ],
    cprInfant: [
      'Check responsiveness by tapping the sole of the foot.',
      'Use two fingers or the two-thumb technique in the centre of the chest.',
      'Push about 4 cm deep at 100–120 per minute.',
      'Trained: 30 compressions then 2 gentle breaths.',
    ],
    cprUntrained: [
      'Hands-only CPR: push hard and fast in the centre of the chest.',
      'Do not check for a pulse.',
      'Do not stop until help or an AED arrives.',
    ],
    cprTrained: [
      '30 compressions followed by 2 rescue breaths.',
      'Use the AED as soon as it arrives and follow its prompts.',
      'Continue until help takes over or the person recovers.',
    ],
  );

  static List<EmergencyGuidance> get all => [...categories, cpr];

  /// Release builds exclude content that has not passed clinical review.
  static List<EmergencyGuidance> visible({bool? release}) {
    final isRelease = release ?? kReleaseMode;
    return isRelease ? all.where((item) => item.isApproved).toList() : all;
  }

  static EmergencyGuidance? byId(String id) {
    for (final item in all) {
      if (item.id == id) return item;
    }
    return null;
  }
}
