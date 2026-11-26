import 'package:flutter/material.dart';

import '../../models/ec_models.dart';
import '../../theme/ec_colors.dart';

class TrackStage {
  const TrackStage({
    required this.title,
    required this.detail,
    required this.icon,
    required this.state,
    required this.time,
    this.demo = false,
  });

  final String title;
  final String detail;
  final IconData icon;
  final TrackStageState state;
  final String time;
  final bool demo;
}

enum TrackStageState { done, now, pending, alert }

extension TrackStageStateX on TrackStageState {
  Color get color => switch (this) {
    TrackStageState.done => EcColors.emerald600,
    TrackStageState.now => EcColors.blue800,
    TrackStageState.pending => EcColors.mutedSoft,
    TrackStageState.alert => EcColors.sos,
  };

  Color get soft => switch (this) {
    TrackStageState.done => EcColors.mint,
    TrackStageState.now => EcColors.blueSoft,
    TrackStageState.pending => EcColors.surface2,
    TrackStageState.alert => EcColors.sosSoft,
  };
}

class TrackMetric {
  const TrackMetric({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final Color soft;
}

class TrackEvidence {
  const TrackEvidence({
    required this.title,
    required this.detail,
    required this.icon,
    required this.available,
    required this.color,
    required this.soft,
  });

  final String title;
  final String detail;
  final IconData icon;
  final bool available;
  final Color color;
  final Color soft;
}

class TrackSafetyTip {
  const TrackSafetyTip({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String title;
  final String body;
  final IconData icon;
  final Color color;
  final Color soft;
}

class TrackOfficeAction {
  const TrackOfficeAction({
    required this.title,
    required this.detail,
    required this.time,
    required this.done,
    required this.icon,
  });

  final String title;
  final String detail;
  final String time;
  final bool done;
  final IconData icon;
}

class TrackFeedbackOption {
  const TrackFeedbackOption({
    required this.label,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color soft;
}

class TrackingSample {
  TrackingSample._();

  static int stageIndex(EcReportStatus status) => switch (status) {
    EcReportStatus.sent => 0,
    EcReportStatus.acknowledged => 1,
    EcReportStatus.inProgress => 2,
    EcReportStatus.escalated => 2,
    EcReportStatus.resolved => 3,
  };

  static List<TrackStage> stages(EcReport report) {
    final index = stageIndex(report.status);
    final escalated = report.status == EcReportStatus.escalated;
    return [
      TrackStage(
        title: 'Requested',
        detail: 'Your report left this phone.',
        icon: Icons.send_rounded,
        state: index > 0
            ? TrackStageState.done
            : index == 0
            ? TrackStageState.now
            : TrackStageState.pending,
        time: 'Just now',
      ),
      TrackStage(
        title: 'Assigned',
        detail: report.acknowledged
            ? '${report.primary} marked it received.'
            : 'Waiting for the desk to mark it received.',
        icon: Icons.mark_email_read_rounded,
        state: index > 1
            ? TrackStageState.done
            : index == 1
            ? TrackStageState.now
            : TrackStageState.pending,
        time: report.acknowledged ? 'EMS update' : 'Expected',
        demo: report.acknowledged,
      ),
      TrackStage(
        title: escalated ? 'Escalated to ER' : 'En route',
        detail: escalated
            ? 'Backup desk named: ${report.backup}.'
            : 'A responder status appears in the sample timeline.',
        icon: escalated
            ? Icons.alt_route_rounded
            : Icons.directions_run_rounded,
        state: index > 2
            ? TrackStageState.done
            : index == 2
            ? (escalated ? TrackStageState.alert : TrackStageState.now)
            : TrackStageState.pending,
        time: index >= 2 ? 'EMS update' : 'Next',
        demo: index >= 2,
      ),
      TrackStage(
        title: 'Closed',
        detail: 'The office closes the case after the situation is safe.',
        icon: Icons.check_circle_rounded,
        state: index >= 3 ? TrackStageState.done : TrackStageState.pending,
        time: index >= 3 ? 'Closed' : 'Pending',
      ),
    ];
  }

  static const metrics = <TrackMetric>[
    TrackMetric(
      value: '4m',
      label: 'Sample assignment',
      icon: Icons.timer_outlined,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    TrackMetric(
      value: '1',
      label: 'Update',
      icon: Icons.forum_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    TrackMetric(
      value: '3',
      label: 'Teams',
      icon: Icons.account_balance_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    TrackMetric(
      value: '2',
      label: 'Photos',
      icon: Icons.photo_library_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
  ];

  static const evidence = <TrackEvidence>[
    TrackEvidence(
      title: 'Your note',
      detail: 'What happened, in your words',
      icon: Icons.notes_rounded,
      available: true,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    TrackEvidence(
      title: 'Sample photos',
      detail: '2 placeholders · never uploaded',
      icon: Icons.photo_library_rounded,
      available: true,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    TrackEvidence(
      title: 'Live location',
      detail: 'Only while the case is open',
      icon: Icons.my_location_rounded,
      available: false,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
    TrackEvidence(
      title: 'Welfare details',
      detail: 'Restricted to CSWDO / WCPD',
      icon: Icons.lock_rounded,
      available: false,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
  ];

  static const safety = <TrackSafetyTip>[
    TrackSafetyTip(
      title: 'Do not wait for a status',
      body: 'If life is at risk, call 911. App updates can be delayed.',
      icon: Icons.phone_in_talk_rounded,
      color: EcColors.sos,
      soft: EcColors.sosSoft,
    ),
    TrackSafetyTip(
      title: 'Keep the area clear',
      body: 'Do not block responders or move barricades.',
      icon: Icons.block_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
    TrackSafetyTip(
      title: 'Add only what changed',
      body: 'Short, factual updates help more than repeated notes.',
      icon: Icons.forum_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
  ];

  static const officeActions = <TrackOfficeAction>[
    TrackOfficeAction(
      title: 'Report received',
      detail: 'The intake desk logs the case number.',
      time: 'Now',
      done: true,
      icon: Icons.inbox_rounded,
    ),
    TrackOfficeAction(
      title: 'Triage and routing',
      detail: 'Cluster and severity are checked.',
      time: 'Next',
      done: false,
      icon: Icons.alt_route_rounded,
    ),
    TrackOfficeAction(
      title: 'Responder assigned',
      detail: 'A field team is named in the demo.',
      time: 'Next',
      done: false,
      icon: Icons.directions_run_rounded,
    ),
    TrackOfficeAction(
      title: 'Case closed',
      detail: 'The office writes the final status.',
      time: 'Later',
      done: false,
      icon: Icons.check_circle_rounded,
    ),
  ];

  static const feedback = <TrackFeedbackOption>[
    TrackFeedbackOption(
      label: 'Clear updates',
      icon: Icons.check_circle_rounded,
      color: EcColors.emerald700,
      soft: EcColors.mint,
    ),
    TrackFeedbackOption(
      label: 'Easy to follow',
      icon: Icons.timeline_rounded,
      color: EcColors.blue800,
      soft: EcColors.blueSoft,
    ),
    TrackFeedbackOption(
      label: 'Too slow',
      icon: Icons.timer_off_rounded,
      color: EcColors.amber800,
      soft: EcColors.amberSoft,
    ),
    TrackFeedbackOption(
      label: 'Needs clarity',
      icon: Icons.help_outline_rounded,
      color: EcColors.violet,
      soft: EcColors.violetSoft,
    ),
  ];

  static const shareChannels = <String, IconData>{
    'Copy case number': Icons.content_copy_rounded,
    'SMS': Icons.sms_rounded,
    'Messenger': Icons.chat_bubble_rounded,
    'Barangay group': Icons.groups_rounded,
  };

  static const resolutionChecklist = <String>[
    'Confirm everyone is safe.',
    'Check the area is clear.',
    'Keep the case number for follow-up.',
    'Call 911 if anything changes.',
  ];

  static const updatePrompts = <String>[
    'Everyone is out of the building.',
    'The area is clear now.',
    'The water is still rising.',
    'A responder has arrived.',
  ];
}
