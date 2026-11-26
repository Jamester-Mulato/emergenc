import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../care/care_models.dart';
import 'map_models.dart';

/// Detailed map filter sheet. The quick chips stay visible on the map; this
/// sheet exposes every layer, radius, service and ordering rule at once.
Future<CareMapFilters?> showCareMapFilterSheet(
  BuildContext context, {
  required CareMapFilters current,
}) {
  return showModalBottomSheet<CareMapFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => _CareMapFilterSheet(current: current),
  );
}

class _CareMapFilterSheet extends StatefulWidget {
  const _CareMapFilterSheet({required this.current});

  final CareMapFilters current;

  @override
  State<_CareMapFilterSheet> createState() => _CareMapFilterSheetState();
}

class _CareMapFilterSheetState extends State<_CareMapFilterSheet> {
  late CareMapCategory _category = widget.current.category;
  late bool _verifiedOnly = widget.current.verifiedOnly;
  late bool _open24Only = widget.current.open24Only;
  late bool _openNow = widget.current.openNow;
  late CareMapRadius _radius = widget.current.radius;
  late Set<String> _services = {...widget.current.services};
  late bool _nearestFirst = widget.current.nearestFirst;

  void _reset() {
    setState(() {
      _category = CareMapCategory.all;
      _verifiedOnly = true;
      _open24Only = false;
      _openNow = false;
      _radius = CareMapRadius.wholeCity;
      _services = <String>{};
      _nearestFirst = false;
    });
  }

  int get _activeCount {
    var count = 0;
    if (_category != CareMapCategory.all) count++;
    if (!_verifiedOnly) count++;
    if (_open24Only) count++;
    if (_openNow) count++;
    if (_radius != CareMapRadius.wholeCity) count++;
    count += _services.length;
    if (_nearestFirst) count++;
    return count;
  }

  void _apply() {
    Navigator.of(context).pop(
      CareMapFilters(
        category: _category,
        verifiedOnly: _verifiedOnly,
        open24Only: _open24Only,
        openNow: _openNow,
        radius: _radius,
        services: Set<String>.from(_services),
        nearestFirst: _nearestFirst,
        need: widget.current.need,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    return Container(
      margin: const EdgeInsets.all(10),
      constraints: BoxConstraints(maxHeight: height * .88),
      decoration: BoxDecoration(
        color: EcColors.surface,
        borderRadius: BorderRadius.circular(EcRadius.xl),
        boxShadow: EcShadows.floating,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: EcColors.borderStrong,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: EcColors.mint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: EcColors.emerald700,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Map filters',
                          style: EcTheme.h3.copyWith(fontSize: 17),
                        ),
                        Text(
                          _activeCount == 0
                              ? 'No extra filters · verified care only'
                              : '$_activeCount active filter${_activeCount == 1 ? '' : 's'}',
                          style: EcTheme.tiny.copyWith(fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                  TextButton(onPressed: _reset, child: const Text('Reset')),
                ],
              ),
              const SizedBox(height: 12),
              _SectionLabel('Care category'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final category in CareMapCategory.values)
                    _ChoicePill(
                      label: category.label,
                      icon: category.icon,
                      selected: _category == category,
                      onTap: () => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _SectionLabel('Layers'),
              const SizedBox(height: 6),
              _ToggleRow(
                title: 'Verified facilities only',
                subtitle: 'Hide any listing the city has not confirmed.',
                icon: Icons.verified_rounded,
                value: _verifiedOnly,
                onChanged: (value) => setState(() => _verifiedOnly = value),
              ),
              const SizedBox(height: 6),
              _ToggleRow(
                title: '24/7 facilities only',
                subtitle: 'Round-the-clock care and medicine.',
                icon: Icons.nightlight_round,
                value: _open24Only,
                onChanged: (value) => setState(() => _open24Only = value),
              ),
              const SizedBox(height: 6),
              _ToggleRow(
                title: 'Open right now',
                subtitle: 'Uses each facility\'s published hours.',
                icon: Icons.schedule_rounded,
                value: _openNow,
                onChanged: (value) => setState(() => _openNow = value),
              ),
              const SizedBox(height: 14),
              _SectionLabel('Radius from your location'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final radius in CareMapRadius.values)
                    _ChoicePill(
                      label: radius.label,
                      icon: radius == CareMapRadius.wholeCity
                          ? Icons.public_rounded
                          : Icons.radio_button_checked_rounded,
                      selected: _radius == radius,
                      onTap: () => setState(() => _radius = radius),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _SectionLabel('Services'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final service in CareFilters.serviceChoices)
                    _ChoicePill(
                      label: service,
                      selected: _services.contains(service),
                      onTap: () => setState(() {
                        if (!_services.add(service)) _services.remove(service);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _ToggleRow(
                title: 'Sort by nearest first',
                subtitle: 'Distance before care capability.',
                icon: Icons.near_me_rounded,
                value: _nearestFirst,
                onChanged: (value) => setState(() => _nearestFirst = value),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: EcSheenButton(
                  label: _activeCount == 0
                      ? 'Apply filters'
                      : 'Apply $_activeCount filter${_activeCount == 1 ? '' : 's'}',
                  height: 46,
                  onPressed: _apply,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Distances and drive times come from a live Mapbox route. '
                'They show a dash until your location and the route resolve.',
                style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 6, 7),
      decoration: BoxDecoration(
        color: value ? EcColors.mint : EcColors.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value ? EcColors.emerald300 : EcColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 15,
            color: value ? EcColors.emerald700 : EcColors.muted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EcTheme.smallStrong.copyWith(fontSize: 10.5)),
                Text(
                  subtitle,
                  style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.35),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: .78,
            child: Switch(value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: EcMotion.fast,
        height: 31,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? EcColors.emerald800 : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? EcColors.emerald800 : EcColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 11,
                color: selected ? Colors.white : EcColors.emerald700,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? Colors.white : EcColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
