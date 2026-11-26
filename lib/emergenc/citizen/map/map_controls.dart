import 'package:flutter/material.dart';

import '../../theme/ec_colors.dart';
import '../../theme/ec_theme.dart';
import '../../theme/ec_tokens.dart';
import '../../widgets/ec_kit.dart';
import '../care/care_models.dart';
import 'map_models.dart';

/// The floating control deck at the top of the live care map. Filtering lives
/// in the dedicated filter button/sheet, so the map itself stays uncluttered.
class CareMapTopPanel extends StatelessWidget {
  const CareMapTopPanel({
    super.key,
    required this.searchController,
    required this.onQueryChanged,
    required this.filters,
    required this.resultCount,
    required this.onFilter,
    required this.onClearNeed,
    required this.onEmergencyCall,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onQueryChanged;
  final CareMapFilters filters;
  final int resultCount;
  final VoidCallback onFilter;
  final VoidCallback onClearNeed;
  final VoidCallback onEmergencyCall;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _CityPill(),
            const Spacer(),
            _RoundAction(
              icon: Icons.tune_rounded,
              badge: filters.activeCount,
              onTap: onFilter,
            ),
            const SizedBox(width: 7),
            _RoundAction(
              icon: Icons.call_rounded,
              danger: true,
              onTap: onEmergencyCall,
            ),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Care map',
                    style: EcTheme.h1.copyWith(
                      fontSize: 27,
                      letterSpacing: -.8,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '$resultCount facilities shown · verified Cabadbaran network',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EcTheme.caption.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: EcColors.emerald900,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: EcColors.lime,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'LIVE',
                    style: EcTheme.tiny.copyWith(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .6,
                      color: EcColors.lime,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        _SearchBar(
          controller: searchController,
          onChanged: onQueryChanged,
          onFilter: onFilter,
        ),
        if (filters.need != null) ...[
          const SizedBox(height: 6),
          _InferenceBanner(need: filters.need!, onClear: onClearNeed),
        ],
      ],
    );
  }
}

class _CityPill extends StatelessWidget {
  const _CityPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.location_on_rounded,
            size: 12,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 3),
          Text(
            'CABADBARAN CITY',
            style: EcTheme.eyebrow.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.onTap,
    this.danger = false,
    this.badge = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool danger;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: danger
                  ? EcColors.sosSoft
                  : Colors.white.withValues(alpha: .96),
              shape: BoxShape.circle,
              border: Border.all(
                color: danger ? EcColors.sosLine : EcColors.border,
              ),
              boxShadow: EcShadows.soft,
            ),
            child: Icon(
              icon,
              size: 17,
              color: danger ? EcColors.sos : EcColors.ink2,
            ),
          ),
          if (badge > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                constraints: const BoxConstraints(minWidth: 16),
                height: 16,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: EcColors.emerald700,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  badge > 9 ? '9+' : '$badge',
                  style: EcTheme.tiny.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onFilter,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.only(left: 12, right: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .97),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: EcColors.border),
        boxShadow: EcShadows.soft,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            size: 18,
            color: EcColors.emerald700,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              style: EcTheme.small.copyWith(fontSize: 11, height: 1.2),
              decoration: InputDecoration(
                isDense: true,
                isCollapsed: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'Search ER, gamot, x-ray or a facility',
                hintStyle: EcTheme.small.copyWith(
                  fontSize: 11,
                  color: EcColors.mutedSoft,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox(width: 2);
              return EcPressable(
                onTap: () {
                  controller.clear();
                  onChanged('');
                },
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: EcColors.mint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 15,
                    color: EcColors.emerald700,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 3),
          EcPressable(
            onTap: onFilter,
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: EcGradients.hero,
                borderRadius: BorderRadius.circular(99),
                boxShadow: EcShadows.greenGlow,
              ),
              child: const Icon(
                Icons.tune_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InferenceBanner extends StatelessWidget {
  const _InferenceBanner({required this.need, required this.onClear});

  final CareNeed need;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 5, 6, 5),
      decoration: BoxDecoration(
        color: EcColors.emerald900,
        borderRadius: BorderRadius.circular(99),
        boxShadow: EcShadows.greenGlow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(need.icon, size: 12, color: EcColors.lime),
          const SizedBox(width: 5),
          Text(
            'Interpreted as ${need.label.toLowerCase()} care',
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 5),
          EcPressable(
            onTap: onClear,
            child: Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 11,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CareMapZoomControls extends StatelessWidget {
  const CareMapZoomControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onRecenter,
    required this.following,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onRecenter;
  final bool following;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: EcColors.border),
        boxShadow: EcShadows.panel,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ZoomButton(
            icon: Icons.add_rounded,
            label: 'Zoom in',
            onTap: onZoomIn,
          ),
          const _ZoomDivider(),
          _ZoomButton(
            icon: Icons.remove_rounded,
            label: 'Zoom out',
            onTap: onZoomOut,
          ),
          const _ZoomDivider(),
          _ZoomButton(
            icon: following
                ? Icons.gps_fixed_rounded
                : Icons.my_location_rounded,
            label: following ? 'Stop following' : 'Follow location',
            accent: following,
            onTap: onRecenter,
          ),
        ],
      ),
    );
  }
}

class _ZoomDivider extends StatelessWidget {
  const _ZoomDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, width: 22, color: EcColors.hairline);
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: EcPressable(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 18,
            color: accent ? EcColors.emerald700 : EcColors.ink2,
          ),
        ),
      ),
    );
  }
}

/// The small pill that brings the carousel back after it is hidden.
class CareMapListToggle extends StatelessWidget {
  const CareMapListToggle({
    super.key,
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: EcColors.emerald900,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: Colors.white.withValues(alpha: .12)),
          boxShadow: EcShadows.floatNav,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.view_carousel_rounded,
              size: 15,
              color: EcColors.lime,
            ),
            const SizedBox(width: 6),
            Text(
              'Show $count care ${count == 1 ? 'option' : 'options'}',
              style: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_up_rounded,
              size: 16,
              color: EcColors.lime,
            ),
          ],
        ),
      ),
    );
  }
}

/// A friendly empty state that floats over the map instead of blanking it.
class CareMapEmptyCard extends StatelessWidget {
  const CareMapEmptyCard({
    super.key,
    required this.onReset,
    required this.onFilter,
  });

  final VoidCallback onReset;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .97),
        borderRadius: BorderRadius.circular(EcRadius.lg),
        border: Border.all(color: EcColors.hairline),
        boxShadow: EcShadows.panel,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: EcColors.mint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.map_outlined,
              size: 20,
              color: EcColors.emerald700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No verified care matches',
            style: EcTheme.smallStrong.copyWith(fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            'Widen the radius, clear a layer or try another care phrase.',
            textAlign: TextAlign.center,
            style: EcTheme.tiny.copyWith(fontSize: 10.5, height: 1.4),
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniAction(label: 'Filters', onTap: onFilter),
              const SizedBox(width: 6),
              _MiniAction(label: 'Reset map', primary: true, onTap: onReset),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return EcPressable(
      onTap: onTap,
      child: Container(
        height: 31,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primary ? EcColors.emerald800 : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: primary ? EcColors.emerald800 : EcColors.border,
          ),
        ),
        child: Text(
          label,
          style: EcTheme.tiny.copyWith(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: primary ? Colors.white : EcColors.inkSoft,
          ),
        ),
      ),
    );
  }
}
