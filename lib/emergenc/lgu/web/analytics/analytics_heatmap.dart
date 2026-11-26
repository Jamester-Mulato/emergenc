import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import '../../../theme/ec_tokens.dart';
import 'analytics_kit.dart';
import 'analytics_models.dart';
import 'analytics_painters.dart';

enum _HeatView { volume, firstTouch }

extension _HeatViewX on _HeatView {
  String get label => switch (this) {
    _HeatView.volume => 'Volume',
    _HeatView.firstTouch => 'First touch',
  };

  String get legendLow => switch (this) {
    _HeatView.volume => 'Fewer reports',
    _HeatView.firstTouch => 'Faster',
  };

  String get legendHigh => switch (this) {
    _HeatView.volume => 'More reports',
    _HeatView.firstTouch => 'Slower',
  };

  List<Color> get palette => switch (this) {
    _HeatView.volume => const [
      Color(0xFFF1FAF4),
      Color(0xFFDDF3E4),
      Color(0xFFB9E8CA),
      Color(0xFF7FD3A1),
      Color(0xFF3FB875),
      Color(0xFF15984F),
      Color(0xFF0E7A3E),
      Color(0xFF0A5B2F),
    ],
    _HeatView.firstTouch => const [
      Color(0xFFF0FAF3),
      Color(0xFFDDF4F1),
      Color(0xFFFEF3C7),
      Color(0xFFF3DBA0),
      Color(0xFFE8A33C),
      Color(0xFFC2410C),
      Color(0xFF9A3412),
      Color(0xFF7C2D12),
    ],
  };
}

/// Weekday × time-block response heatmap. Volume and first-touch views share
/// the same grid so the staffing story stays in one place.
class ResponseHeatmapSection extends StatefulWidget {
  const ResponseHeatmapSection({super.key, required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  State<ResponseHeatmapSection> createState() => _ResponseHeatmapSectionState();
}

class _ResponseHeatmapSectionState extends State<ResponseHeatmapSection> {
  _HeatView _view = _HeatView.volume;
  late int _selected = _peakIndex(widget.snapshot);

  static int _peakIndex(AnalyticsSnapshot snapshot) {
    var index = 0;
    var best = -1;
    for (var i = 0; i < snapshot.heatCells.length; i++) {
      if (snapshot.heatCells[i].count > best) {
        best = snapshot.heatCells[i].count;
        index = i;
      }
    }
    return index;
  }

  @override
  void didUpdateWidget(covariant ResponseHeatmapSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.snapshot.period != widget.snapshot.period ||
        _selected >= widget.snapshot.heatCells.length) {
      _selected = _peakIndex(widget.snapshot);
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final cells = snapshot.heatCells;
    final selected = cells[_selected.clamp(0, cells.length - 1)];
    final peak = snapshot.peakCell;
    final quiet = snapshot.quietestCell;
    final values = _view == _HeatView.volume
        ? [for (final cell in cells) cell.count]
        : [for (final cell in cells) (cell.ackMinutes * 10).round()];
    final peakValue = values.reduce(math.max);
    return AnalyticsPanel(
      eyebrow: 'WHEN IT HAPPENS',
      title: 'Response heatmap',
      subtitle: 'Seven days by three-hour block. Each cell is a sample count, not a live dispatch log.',
      icon: Icons.grid_on_rounded,
      iconColor: EcColors.emerald700,
      iconSoft: EcColors.mint,
      trailing: AnalyticsSegmented(
        options: _HeatView.values
            .map((view) => view.label)
            .toList(growable: false),
        selected: _view.label,
        onSelected: (value) {
          setState(() {
            _view = value == 'Volume' ? _HeatView.volume : _HeatView.firstTouch;
          });
        },
        minWidth: 148,
        fontSize: 8.5,
      ),
      footer: Row(
        children: [
          Expanded(
            child: AnalyticsFootnote(
              text: 'Peak volume lands in the Friday–Saturday evening blocks; the first-touch view shows the slower overnight cells behind that volume. Sample aggregate pattern.',
              icon: Icons.schedule_rounded,
            ),
          ),
          const SizedBox(width: 8),
          AnalyticsPill(
            label: _view == _HeatView.volume
                ? 'reports / cell'
                : 'minutes / cell',
            color: EcColors.emerald700,
            soft: EcColors.emerald50,
            fontSize: 7.5,
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 920;
          final heatmap = _HeatmapGrid(
            cells: cells,
            values: values,
            peakValue: peakValue,
            selected: _selected,
            palette: _view.palette,
            view: _view,
            onSelect: (index) => setState(() => _selected = index),
            selectedCell: selected,
          );
          final side = _HeatSide(
            snapshot: snapshot,
            view: _view,
            selected: selected,
            peak: peak,
            quiet: quiet,
          );
          if (!wide) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [heatmap, const SizedBox(height: 14), side],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: heatmap),
              const SizedBox(width: 18),
              SizedBox(width: 306, child: side),
            ],
          );
        },
      ),
    );
  }
}

class _HeatmapGrid extends StatelessWidget {
  const _HeatmapGrid({
    required this.cells,
    required this.values,
    required this.peakValue,
    required this.selected,
    required this.palette,
    required this.view,
    required this.onSelect,
    required this.selectedCell,
  });

  final List<HeatCell> cells;
  final List<int> values;
  final int peakValue;
  final int selected;
  final List<Color> palette;
  final _HeatView view;
  final ValueChanged<int> onSelect;
  final HeatCell selectedCell;

  static const _columns = 8;
  static const _rows = 7;
  static const _gap = 4.0;
  static const _cellHeight = 30.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth = math.max(590.0, constraints.maxWidth);
        final gridHeight = _cellHeight * _rows + _gap * (_rows - 1);
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SizedBox(
                  width: 42,
                  child: Text(
                    'DAY',
                    style: TextStyle(
                      fontFamily: EcTheme.buttonFamily,
                      fontSize: 7.5,
                      letterSpacing: .6,
                      fontWeight: FontWeight.w700,
                      color: EcColors.mutedSoft,
                    ),
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      for (var block = 0; block < _columns; block++)
                        Expanded(
                          child: Text(
                            AnalyticsSample.timeBlocks[block],
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AnalyticsType.micro.copyWith(
                              fontSize: 7.5,
                              color: EcColors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 42,
                  child: Column(
                    children: [
                      for (var day = 0; day < _rows; day++)
                        SizedBox(
                          height: day == _rows - 1
                              ? _cellHeight
                              : _cellHeight + _gap,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AnalyticsSample.shortWeekdays[day],
                              style: AnalyticsType.micro.copyWith(
                                fontSize: 8.5,
                                color: selectedCell.dayIndex == day
                                    ? EcColors.emerald800
                                    : EcColors.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: SizedBox(
                    height: gridHeight,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        final index = analyticsHeatCellAt(
                          localPosition: details.localPosition,
                          size: Size(contentWidth - 46, gridHeight),
                          columns: _columns,
                          rows: _rows,
                          gap: _gap,
                        );
                        if (index != null) onSelect(index);
                      },
                      child: CustomPaint(
                        painter: AnalyticsHeatmapPainter(
                          values: values,
                          peak: peakValue,
                          selected: selected,
                          columns: _columns,
                          rows: _rows,
                          gap: _gap,
                          radius: 5,
                          gradientColors: palette,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                _HeatScale(
                  colors: palette,
                  low: view.legendLow,
                  high: view.legendHigh,
                ),
                const SizedBox(width: 12),
                const Spacer(),
                Text(
                  'Tap a cell to inspect',
                  style: AnalyticsType.micro.copyWith(fontSize: 8),
                ),
              ],
            ),
            const SizedBox(height: 11),
            _HeatSelectionDetail(
              cell: selectedCell,
              view: view,
              percent:
                  selectedCell.count /
                  math.max(
                    1,
                    cells.fold<int>(0, (sum, cell) => sum + cell.count),
                  ),
            ),
          ],
        );
        if (constraints.maxWidth < 590) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: contentWidth, child: content),
          );
        }
        return content;
      },
    );
  }
}

class _HeatScale extends StatelessWidget {
  const _HeatScale({
    required this.colors,
    required this.low,
    required this.high,
  });

  final List<Color> colors;
  final String low;
  final String high;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(low, style: AnalyticsType.micro.copyWith(fontSize: 8)),
        const SizedBox(width: 5),
        for (var i = 0; i < 6; i++)
          Container(
            width: 13,
            height: 8,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color: colors[((i + 1) / 6 * (colors.length - 1)).round()],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 4),
        Text(high, style: AnalyticsType.micro.copyWith(fontSize: 8)),
      ],
    );
  }
}

class _HeatSelectionDetail extends StatelessWidget {
  const _HeatSelectionDetail({
    required this.cell,
    required this.view,
    required this.percent,
  });

  final HeatCell cell;
  final _HeatView view;
  final double percent;

  @override
  Widget build(BuildContext context) {
    final color = cell.topCluster.color;
    return AnimatedContainer(
      duration: EcMotion.standard,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EcColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .11),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(cell.topCluster.icon, size: 16, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      cell.windowLabel,
                      style: AnalyticsType.bodyStrong.copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(width: 5),
                    AnalyticsPill(
                      label: '${cell.count} reports',
                      color: EcColors.emerald700,
                      soft: EcColors.mint,
                      fontSize: 7.5,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${analyticsPercent(percent, decimals: 1)} of the displayed window · median first touch ${analyticsMinutes(cell.ackMinutes)} · ${cell.topCluster.label} is the top cluster.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.micro.copyWith(
                    fontSize: 8.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            view == _HeatView.volume
                ? '${cell.count}'
                : analyticsMinutes(cell.ackMinutes),
            style: AnalyticsType.numberSmall.copyWith(
              fontSize: 18,
              color: view == _HeatView.volume ? EcColors.emerald800 : color,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeatSide extends StatelessWidget {
  const _HeatSide({
    required this.snapshot,
    required this.view,
    required this.selected,
    required this.peak,
    required this.quiet,
  });

  final AnalyticsSnapshot snapshot;
  final _HeatView view;
  final HeatCell selected;
  final HeatCell peak;
  final HeatCell quiet;

  @override
  Widget build(BuildContext context) {
    final dayCells = snapshot.heatCells
        .where((cell) => cell.dayIndex == selected.dayIndex)
        .toList(growable: false);
    final values = [for (final cell in dayCells) cell.count.toDouble()];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF073822), Color(0xFF0A5B2F)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    size: 13,
                    color: EcColors.lime,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'PEAK WINDOW',
                      style: AnalyticsType.eyebrow.copyWith(
                        fontSize: 8,
                        color: EcColors.lime,
                      ),
                    ),
                  ),
                  AnalyticsPill(
                    label: '${peak.count} reports',
                    color: EcColors.emerald950,
                    soft: EcColors.lime,
                    fontSize: 7.5,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${peak.dayLabel} · ${peak.blockLabel}',
                style: AnalyticsType.bodyStrong.copyWith(
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Highest sample volume of the window. Median first touch ${analyticsMinutes(peak.ackMinutes)}; ${peak.topCluster.shortLabel.toLowerCase()} is the leading cluster.',
                style: AnalyticsType.micro.copyWith(
                  fontSize: 8.5,
                  height: 1.45,
                  color: EcColors.heroMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _HeatSideStat(
          icon: Icons.nightlight_outlined,
          label: 'Quietest window',
          value: '${quiet.dayLabel} · ${quiet.blockLabel}',
          note:
              '${quiet.count} reports · ${analyticsMinutes(quiet.ackMinutes)} first touch',
          color: EcColors.blue800,
          soft: EcColors.blueSoft,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: EcColors.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: EcColors.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${selected.dayLabel.toUpperCase()} RHYTHM',
                    style: AnalyticsType.label.copyWith(
                      fontSize: 8,
                      color: EcColors.mutedSoft,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '8 blocks',
                    style: AnalyticsType.micro.copyWith(fontSize: 8),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              SizedBox(
                height: 38,
                child: CustomPaint(
                  painter: AnalyticsMiniBarsPainter(
                    values: values,
                    color: EcColors.emerald300,
                    highlight: selected.blockIndex,
                    highlightColor: EcColors.emerald700,
                    gap: 4,
                    radius: 3,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text('00', style: AnalyticsType.micro.copyWith(fontSize: 7)),
                  const Spacer(),
                  Text('12', style: AnalyticsType.micro.copyWith(fontSize: 7)),
                  const Spacer(),
                  Text('24', style: AnalyticsType.micro.copyWith(fontSize: 7)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AnalyticsScopeNote(
          icon: Icons.straighten_rounded,
          text: 'Heatmap cells aggregate the sample window into weekday blocks. They are not real-time dispatch positions and do not include reports without a landmark.',
        ),
      ],
    );
  }
}

class _HeatSideStat extends StatelessWidget {
  const _HeatSideStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.note,
    required this.color,
    required this.soft,
  });

  final IconData icon;
  final String label;
  final String value;
  final String note;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: soft.withValues(alpha: .48),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: .11)),
      ),
      child: Row(
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .65),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 13, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: AnalyticsType.micro.copyWith(
                    fontSize: 7.5,
                    letterSpacing: .5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.bodyStrong.copyWith(fontSize: 9.5),
                ),
                Text(
                  note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AnalyticsType.micro.copyWith(fontSize: 7.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
