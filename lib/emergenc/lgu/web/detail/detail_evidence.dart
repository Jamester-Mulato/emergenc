import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import 'detail_kit.dart';
import 'detail_models.dart';
import 'detail_painters.dart';

// ---------------------------------------------------------------------------
// Evidence panel
// ---------------------------------------------------------------------------

class DetailEvidencePanel extends StatefulWidget {
  const DetailEvidencePanel({
    super.key,
    required this.report,
    this.onOpenItem,
    this.onOpenMap,
    this.onViewChain,
    this.onCopyLocation,
  });

  final EcReport report;
  final ValueChanged<DetailEvidenceItem>? onOpenItem;
  final VoidCallback? onOpenMap;
  final VoidCallback? onViewChain;
  final VoidCallback? onCopyLocation;

  @override
  State<DetailEvidencePanel> createState() => _DetailEvidencePanelState();
}

class _DetailEvidencePanelState extends State<DetailEvidencePanel> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final items = DetailSample.evidence(widget.report);
    final selected = items[_selected.clamp(0, items.length - 1)];
    return DetailPanel(
      icon: Icons.inventory_2_rounded,
      eyebrow: 'Evidence',
      title: 'Media & evidence',
      subtitle: 'What the resident shared, and how the desk sees it.',
      badge: DetailChip(
        label: '${items.length} ITEMS',
        color: EcColors.road,
        soft: EcColors.roadSoft,
        fontSize: 9,
        dense: true,
      ),
      trailing: DetailIconButton(
        icon: Icons.link_rounded,
        tooltip: 'Evidence chain of custody',
        onPressed: widget.onViewChain,
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      footer: _footer(context, items),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MediaStrip(
            items: items,
            selected: _selected,
            onSelected: (index) => setState(() => _selected = index),
          ),
          const SizedBox(height: 11),
          _SelectedPreview(
            item: selected,
            report: widget.report,
            onOpen: widget.onOpenItem == null
                ? null
                : () => widget.onOpenItem!(selected),
          ),
          const SizedBox(height: 13),
          _ReporterNoteCard(report: widget.report),
          const SizedBox(height: 12),
          _LocationCard(
            report: widget.report,
            onOpenMap: widget.onOpenMap,
            onCopyLocation: widget.onCopyLocation,
          ),
          const SizedBox(height: 11),
          _EvidenceMetaStrip(report: widget.report),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, List<DetailEvidenceItem> items) {
    final available = items.where((item) => item.available).length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 500;
        final text = Row(
          children: [
            const Icon(
              Icons.science_rounded,
              size: 12,
              color: EcColors.amber800,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                '$available available · sample media only · no resident photos',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.tiny.copyWith(
                  fontSize: 9,
                  color: EcColors.amber800,
                ),
              ),
            ),
          ],
        );
        final action = DetailButton(
          label: 'Chain of custody',
          icon: Icons.history_rounded,
          tone: DetailButtonTone.ghost,
          size: DetailButtonSize.small,
          onPressed: widget.onViewChain,
        );
        return narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  text,
                  const SizedBox(height: 5),
                  Align(alignment: Alignment.centerLeft, child: action),
                ],
              )
            : Row(
                children: [
                  Expanded(child: text),
                  action,
                ],
              );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Horizontal media strip
// ---------------------------------------------------------------------------

class _MediaStrip extends StatelessWidget {
  const _MediaStrip({
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<DetailEvidenceItem> items;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return SizedBox(
            width: 164,
            child: _MediaTile(
              item: items[index],
              selected: index == selected,
              onTap: () => onSelected(index),
            ),
          );
        },
      ),
    );
  }
}

class _MediaTile extends StatefulWidget {
  const _MediaTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final DetailEvidenceItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_MediaTile> createState() => _MediaTileState();
}

class _MediaTileState extends State<_MediaTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: EcMotion.fast,
          transform: Matrix4.translationValues(0, _hover ? -2 : 0, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.selected ? EcColors.emerald600 : EcColors.hairline,
              width: widget.selected ? 2 : 1,
            ),
            boxShadow: widget.selected
                ? [
                    BoxShadow(
                      color: EcColors.emerald600.withValues(alpha: .16),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : DetailShadows.soft,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _MediaThumb(item: item),
                Positioned(
                  left: 8,
                  top: 8,
                  child: DetailChip(
                    label: item.kind.label.toUpperCase(),
                    color: Colors.white,
                    soft: Colors.black.withValues(alpha: .32),
                    icon: item.kind.icon,
                    fontSize: 9,
                    dense: true,
                  ),
                ),
                if (item.restricted)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 21,
                      height: 21,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: .3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_rounded,
                        size: 11,
                        color: Colors.white,
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 18, 8, 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: .62),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: EcTheme.headingFamily,
                            fontSize: 10.5,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          item.duration.isNotEmpty
                              ? '${item.duration} · ${item.size}'
                              : item.size,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: EcTheme.bodyFamily,
                            fontSize: 9,
                            height: 1.2,
                            color: Colors.white.withValues(alpha: .74),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.selected)
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: EcColors.lime,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 10,
                        color: EcColors.emerald900,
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

class _MediaThumb extends StatelessWidget {
  const _MediaThumb({required this.item});
  final DetailEvidenceItem item;

  @override
  Widget build(BuildContext context) {
    if (item.kind == DetailEvidenceKind.voice) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: item.colors,
          ),
        ),
        padding: const EdgeInsets.fromLTRB(10, 34, 10, 30),
        child: CustomPaint(
          painter: DetailWaveformPainter(
            seed: 31,
            color: EcColors.sky,
            soft: Colors.white.withValues(alpha: .28),
            progress: .42,
            bars: 28,
          ),
        ),
      );
    }
    if (item.kind == DetailEvidenceKind.location) {
      return Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(
            painter: DetailMiniMapPainter(
              accent: EcColors.emerald700,
              compact: true,
              showLabels: false,
            ),
          ),
          Container(color: Colors.black.withValues(alpha: .08)),
        ],
      );
    }
    if (item.kind == DetailEvidenceKind.note) {
      return Container(
        padding: const EdgeInsets.fromLTRB(12, 28, 12, 28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: item.colors,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.format_quote_rounded,
              size: 22,
              color: EcColors.lime,
            ),
            const SizedBox(height: 4),
            Text(
              item.detail,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: EcTheme.bodyFamily,
                fontSize: 9.5,
                height: 1.35,
                color: Colors.white.withValues(alpha: .78),
              ),
            ),
          ],
        ),
      );
    }
    if (item.kind == DetailEvidenceKind.transcript) {
      return Container(
        padding: const EdgeInsets.fromLTRB(12, 30, 12, 30),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: item.colors,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bubble(56, .9),
            const SizedBox(height: 4),
            _bubble(78, .62),
            const SizedBox(height: 4),
            _bubble(42, .82),
          ],
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: item.colors,
            ),
          ),
        ),
        const IgnorePointer(
          child: CustomPaint(
            painter: DetailHeroPatternPainter(
              opacity: .14,
              accent: EcColors.lime,
            ),
          ),
        ),
        Center(
          child: Icon(
            item.kind.icon,
            size: 30,
            color: Colors.white.withValues(alpha: .6),
          ),
        ),
      ],
    );
  }

  Widget _bubble(double width, double alpha) {
    return Container(
      width: width,
      height: 9,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: alpha * .42),
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Selected preview
// ---------------------------------------------------------------------------

class _SelectedPreview extends StatelessWidget {
  const _SelectedPreview({
    required this.item,
    required this.report,
    this.onOpen,
  });

  final DetailEvidenceItem item;
  final EcReport report;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: EcColors.hairline),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 480;
          final visual = _visual(context, narrow);
          final copy = _copy(context, narrow);
          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 138, child: visual),
                const SizedBox(height: 11),
                copy,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 190, height: 132, child: visual),
              const SizedBox(width: 13),
              Expanded(child: copy),
            ],
          );
        },
      ),
    );
  }

  Widget _visual(BuildContext context, bool narrow) {
    if (item.kind == DetailEvidenceKind.voice) {
      return Container(
        padding: const EdgeInsets.fromLTRB(14, 22, 14, 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: item.colors,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Expanded(
              child: CustomPaint(
                painter: DetailWaveformPainter(
                  seed: 19,
                  color: EcColors.lime,
                  soft: Colors.white.withValues(alpha: .24),
                  progress: .36,
                  bars: 42,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '00:00',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 9,
                    color: EcColors.heroMuted,
                  ),
                ),
                const Spacer(),
                Text(
                  item.duration,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 9,
                    color: EcColors.heroMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    if (item.kind == DetailEvidenceKind.location) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: const CustomPaint(
          painter: DetailMiniMapPainter(
            accent: EcColors.emerald700,
            compact: true,
            showLabels: false,
          ),
        ),
      );
    }
    if (item.kind == DetailEvidenceKind.note) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: EcColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.format_quote_rounded,
              size: 25,
              color: EcColors.emerald600,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                item.detail,
                maxLines: narrow ? 4 : 5,
                overflow: TextOverflow.ellipsis,
                style: EcTheme.tiny.copyWith(
                  fontSize: 10.5,
                  height: 1.5,
                  color: EcColors.inkSoft,
                ),
              ),
            ),
            const SizedBox(height: 5),
            DetailMeta(
              icon: Icons.lock_outline_rounded,
              label: item.meta,
              fontSize: 9,
            ),
          ],
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: item.colors,
              ),
            ),
          ),
          const CustomPaint(painter: DetailHeroPatternPainter(opacity: .16)),
          Center(
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .12),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: .18)),
              ),
              child: Icon(
                item.kind.icon,
                size: 24,
                color: Colors.white.withValues(alpha: .86),
              ),
            ),
          ),
          Positioned(
            left: 9,
            bottom: 9,
            child: DetailChip(
              label: 'SAMPLE FRAME',
              color: Colors.white,
              soft: Colors.black.withValues(alpha: .3),
              fontSize: 9,
              dense: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _copy(BuildContext context, bool narrow) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 5,
          runSpacing: 5,
          children: [
            DetailChip(
              label: item.kind.label,
              color: item.kind.color,
              soft: item.kind.soft,
              icon: item.kind.icon,
              fontSize: 9,
              dense: true,
            ),
            DetailChip(
              label: item.available ? 'Available' : 'Unavailable',
              color: item.available ? EcColors.emerald700 : EcColors.red700,
              soft: item.available ? EcColors.mint : EcColors.redSoft,
              fontSize: 9,
              dense: true,
            ),
            if (item.restricted)
              const DetailChip(
                label: 'Restricted',
                color: EcColors.violet,
                soft: EcColors.violetSoft,
                fontSize: 9,
                dense: true,
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: EcTheme.h3.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 2),
        Text(
          item.caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
        ),
        const SizedBox(height: 5),
        Text(
          item.detail,
          maxLines: narrow ? 3 : 2,
          overflow: TextOverflow.ellipsis,
          style: EcTheme.tiny.copyWith(
            fontSize: 10,
            height: 1.45,
            color: EcColors.inkSoft,
          ),
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 10,
          runSpacing: 5,
          children: [
            DetailMeta(
              icon: Icons.data_usage_rounded,
              label: item.size,
              fontSize: 9,
            ),
            DetailMeta(
              icon: Icons.verified_user_rounded,
              label: item.meta,
              fontSize: 9,
            ),
            DetailMeta(
              icon: Icons.schedule_rounded,
              label: detailAgo(report.sentAt),
              fontSize: 9,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            DetailButton(
              label: item.kind == DetailEvidenceKind.location
                  ? 'Open map'
                  : 'Open item',
              icon: item.kind == DetailEvidenceKind.location
                  ? Icons.map_rounded
                  : Icons.open_in_full_rounded,
              tone: DetailButtonTone.secondary,
              size: DetailButtonSize.small,
              onPressed: onOpen,
            ),
            const SizedBox(width: 6),
            DetailButton(
              label: 'Metadata',
              icon: Icons.info_outline_rounded,
              tone: DetailButtonTone.ghost,
              size: DetailButtonSize.small,
              onPressed: onOpen,
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Reporter note
// ---------------------------------------------------------------------------

class _ReporterNoteCard extends StatelessWidget {
  const _ReporterNoteCard({required this.report});
  final EcReport report;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFDFEFD), Color(0xFFF5FBF7)],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: EcColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: DetailMicroLabel('What the reporter wrote'),
              ),
              const SizedBox(width: 5),
              DetailChip(
                label: report.anonymous ? 'ANONYMOUS' : 'NAME ATTACHED',
                color: report.anonymous
                    ? EcColors.emerald700
                    : EcColors.amber800,
                soft: report.anonymous ? EcColors.mint : EcColors.amberSoft,
                fontSize: 9,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.format_quote_rounded,
                size: 22,
                color: EcColors.emerald600,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  DetailSample.summary(report),
                  style: EcTheme.small.copyWith(
                    fontSize: 11.5,
                    height: 1.55,
                    color: EcColors.inkSoft,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          if (report.helperNeeded.isNotEmpty)
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (final helper in report.helperNeeded)
                  DetailChip(
                    label: helper,
                    color: EcColors.blue800,
                    soft: EcColors.blueSoft,
                    fontSize: 9,
                    dense: true,
                  ),
              ],
            ),
          const SizedBox(height: 6),
          Text(
            'Sample note · never a real resident statement.',
            style: EcTheme.tiny.copyWith(fontSize: 9),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Location
// ---------------------------------------------------------------------------

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.report,
    this.onOpenMap,
    this.onCopyLocation,
  });

  final EcReport report;
  final VoidCallback? onOpenMap;
  final VoidCallback? onCopyLocation;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EcColors.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 9),
            child: Row(
              children: [
                const DetailIconTile(
                  icon: Icons.map_rounded,
                  color: EcColors.med,
                  soft: EcColors.medSoft,
                  size: 32,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Approximate location',
                        style: EcTheme.smallStrong.copyWith(fontSize: 11.5),
                      ),
                      Text(
                        '${report.barangay} · ${report.landmark}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EcTheme.tiny.copyWith(fontSize: 9.5),
                      ),
                    ],
                  ),
                ),
                DetailChip(
                  label: 'PIN ±18 m',
                  color: EcColors.med,
                  soft: EcColors.medSoft,
                  fontSize: 9,
                  dense: true,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 190,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(
                    painter: DetailMiniMapPainter(
                      accent: EcColors.emerald700,
                      showRoute: true,
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: DetailChip(
                    label: report.barangay,
                    color: EcColors.emerald800,
                    soft: Colors.white.withValues(alpha: .94),
                    icon: Icons.pin_drop_rounded,
                    fontSize: 9,
                    dense: true,
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: DetailChip(
                    label: 'Boundary shown',
                    color: EcColors.inkSoft,
                    soft: Colors.white.withValues(alpha: .94),
                    fontSize: 9,
                    dense: true,
                  ),
                ),
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: DetailButton(
                    label: 'Open map',
                    icon: Icons.open_in_new_rounded,
                    tone: DetailButtonTone.secondary,
                    size: DetailButtonSize.small,
                    onPressed: onOpenMap,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 430;
                final meta = Wrap(
                  spacing: 11,
                  runSpacing: 5,
                  children: [
                    const DetailMeta(
                      icon: Icons.gps_fixed_rounded,
                      label: 'GPS accuracy: good',
                      fontSize: 9,
                    ),
                    const DetailMeta(
                      icon: Icons.visibility_off_rounded,
                      label: 'Exact pin restricted',
                      fontSize: 9,
                    ),
                    DetailMeta(
                      icon: Icons.schedule_rounded,
                      label: 'Reported ${detailClock(report.sentAt)}',
                      fontSize: 9,
                    ),
                  ],
                );
                final action = DetailButton(
                  label: 'Copy pin',
                  icon: Icons.copy_rounded,
                  tone: DetailButtonTone.ghost,
                  size: DetailButtonSize.small,
                  onPressed: onCopyLocation,
                );
                if (narrow) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [meta, const SizedBox(height: 5), action],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: meta),
                    action,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Evidence meta strip
// ---------------------------------------------------------------------------

class _EvidenceMetaStrip extends StatelessWidget {
  const _EvidenceMetaStrip({required this.report});
  final EcReport report;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        DetailChip(
          label: report.mediaCount == 0
              ? 'No photos shared'
              : '${report.mediaCount} photo${report.mediaCount == 1 ? '' : 's'}',
          color: EcColors.road,
          soft: EcColors.roadSoft,
          icon: Icons.photo_library_rounded,
          fontSize: 9,
          dense: true,
        ),
        const DetailChip(
          label: 'EXIF stripped',
          color: EcColors.blue800,
          soft: EcColors.blueSoft,
          icon: Icons.auto_fix_high_rounded,
          fontSize: 9,
          dense: true,
        ),
        const DetailChip(
          label: 'Access logged',
          color: EcColors.violet,
          soft: EcColors.violetSoft,
          icon: Icons.visibility_rounded,
          fontSize: 9,
          dense: true,
        ),
        DetailChip(
          label: 'Locked after resolution',
          color: EcColors.muted,
          soft: EcColors.surface2,
          icon: Icons.lock_clock_rounded,
          fontSize: 9,
          dense: true,
        ),
      ],
    );
  }
}
