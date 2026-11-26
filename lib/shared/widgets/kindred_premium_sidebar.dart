import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/settings_provider.dart';
import 'exotic_design_primitives.dart';

/// Exotic obsidian-glass vertical sidebar rail with fluid spring transitions,
/// hover micro-elevation, soft sage-green (#E1F5D6) active state, hairline group dividers,
/// and vertical stacked "K I N D R E D" editorial typography.
class KindredPremiumSidebar extends StatefulWidget {
  final String currentLocation;
  final VoidCallback? onBrandTap;
  final VoidCallback? onCloseDrawer;

  const KindredPremiumSidebar({
    super.key,
    required this.currentLocation,
    this.onBrandTap,
    this.onCloseDrawer,
  });

  @override
  State<KindredPremiumSidebar> createState() => _KindredPremiumSidebarState();
}

class _KindredPremiumSidebarState extends State<KindredPremiumSidebar> {
  bool _expanded = false;

  void _navigate(BuildContext context, String path) {
    widget.onCloseDrawer?.call();
    context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.currentLocation;
    final reducedMotion = context.watch<SettingsProvider>().reducedMotion;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 160);

    return AnimatedContainer(
      duration: animDuration,
      curve: Curves.easeOutQuart,
      width: _expanded ? 220 : 70,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1D2024),
            Color(0xFF121417),
            Color(0xFF0B0C0E),
          ],
        ),
        border: const Border(
          right: BorderSide(color: Color(0xFF2B2F35), width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.obsidian.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showLabels = _expanded && constraints.maxWidth >= 145;

            return Column(
              children: [
                const SizedBox(height: 16),
                // Top Brand Mark + Animated Title Reveal
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: showLabels ? 14 : 0),
                  child: InkWell(
                    onTap: () {
                      widget.onCloseDrawer?.call();
                      widget.onBrandTap?.call();
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Row(
                      mainAxisAlignment: showLabels
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.mintSage,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.mintSage.withValues(alpha: 0.25),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const FourPointSparkle(
                            size: 16,
                            color: AppColors.obsidian,
                          ),
                        ),
                        if (showLabels) ...[
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kindred Path',
                                  style: AppTypography.headingSmall.copyWith(
                                    fontSize: 15.5,
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'care & screening',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11,
                                    color: AppColors.mintSage
                                        .withValues(alpha: 0.8),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                const _SidebarHairlineDivider(),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      children: [
                        // Group 1: Home & Assessments
                        _SidebarRailItem(
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          label: 'Home',
                          active: loc == '/dashboard',
                          showLabel: showLabels,
                          reducedMotion: reducedMotion,
                          onTap: () => _navigate(context, '/dashboard'),
                        ),
                        const SizedBox(height: 10),
                        _SidebarRailItem(
                          icon: Icons.assignment_outlined,
                          activeIcon: Icons.assignment_rounded,
                          label: 'Assessments',
                          active: loc.startsWith('/assessment') ||
                              loc.startsWith('/questionnaire'),
                          showLabel: showLabels,
                          reducedMotion: reducedMotion,
                          onTap: () => _navigate(context, '/assessments'),
                        ),

                        const SizedBox(height: 14),
                        const _SidebarHairlineDivider(),
                        const SizedBox(height: 14),

                        // Group 2: Child Profiles & Reports
                        _SidebarRailItem(
                          icon: Icons.people_outline_rounded,
                          activeIcon: Icons.people_rounded,
                          label: 'Child Profiles',
                          active: loc.startsWith('/profile'),
                          showLabel: showLabels,
                          reducedMotion: reducedMotion,
                          onTap: () => _navigate(context, '/profiles'),
                        ),
                        const SizedBox(height: 10),
                        _SidebarRailItem(
                          icon: Icons.analytics_outlined,
                          activeIcon: Icons.analytics_rounded,
                          label: 'Reports',
                          active: loc.startsWith('/report'),
                          showLabel: showLabels,
                          reducedMotion: reducedMotion,
                          onTap: () => _navigate(context, '/reports'),
                        ),

                        const SizedBox(height: 14),
                        const _SidebarHairlineDivider(),
                        const SizedBox(height: 14),

                        // Group 3: Find Support Map & Parent Guides
                        _SidebarRailItem(
                          icon: Icons.place_outlined,
                          activeIcon: Icons.place_rounded,
                          label: 'Find Support',
                          active: loc.startsWith('/find-support'),
                          showLabel: showLabels,
                          reducedMotion: reducedMotion,
                          onTap: () => _navigate(context, '/find-support'),
                        ),
                        const SizedBox(height: 10),
                        _SidebarRailItem(
                          icon: Icons.menu_book_outlined,
                          activeIcon: Icons.menu_book_rounded,
                          label: 'Parent Guides',
                          active: loc.startsWith('/help'),
                          showLabel: showLabels,
                          reducedMotion: reducedMotion,
                          onTap: () => _navigate(context, '/help'),
                        ),

                        const SizedBox(height: 14),
                        const _SidebarHairlineDivider(),
                        const SizedBox(height: 14),

                        // Group 4: Settings & Expand Toggle
                        _SidebarRailItem(
                          icon: Icons.settings_outlined,
                          activeIcon: Icons.settings_rounded,
                          label: 'Settings',
                          active: loc.startsWith('/settings'),
                          showLabel: showLabels,
                          reducedMotion: reducedMotion,
                          onTap: () => _navigate(context, '/settings'),
                        ),
                        const SizedBox(height: 10),
                        _SidebarRailItem(
                          icon: _expanded
                              ? Icons.keyboard_double_arrow_left_rounded
                              : Icons.keyboard_double_arrow_right_rounded,
                          activeIcon: Icons.keyboard_double_arrow_left_rounded,
                          label: _expanded ? 'Collapse' : 'Expand menu',
                          active: false,
                          showLabel: showLabels,
                          reducedMotion: reducedMotion,
                          onTap: () => setState(() => _expanded = !_expanded),
                        ),
                      ],
                    ),
                  ),
                ),

                // Vertical stacked editorial brand lettering at base
                if (!showLabels)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16, top: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: 'KINDRED'
                          .split('')
                          .map(
                            (ch) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                ch,
                                style: AppTypography.labelMedium.copyWith(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.42),
                                  letterSpacing: 1.5,
                                  height: 1.0,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.mintSage,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'SCREENING SUPPORT',
                            style: AppTypography.labelMedium.copyWith(
                              fontSize: 10.5,
                              letterSpacing: 1.1,
                              color: Colors.white.withValues(alpha: 0.55),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SidebarHairlineDivider extends StatelessWidget {
  const _SidebarHairlineDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.02),
              Colors.white.withValues(alpha: 0.16),
              Colors.white.withValues(alpha: 0.02),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarRailItem extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final bool showLabel;
  final bool reducedMotion;
  final VoidCallback onTap;

  const _SidebarRailItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.showLabel,
    required this.reducedMotion,
    required this.onTap,
  });

  @override
  State<_SidebarRailItem> createState() => _SidebarRailItemState();
}

class _SidebarRailItemState extends State<_SidebarRailItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final duration = widget.reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 140);

    final content = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        button: true,
        selected: widget.active,
        label: widget.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                AnimatedContainer(
                  duration: duration,
                  curve: Curves.easeOutQuart,
                  height: 44,
                  margin: EdgeInsets.symmetric(
                    horizontal: widget.showLabel ? 12 : 10,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.showLabel ? 12 : 0,
                  ),
                  decoration: BoxDecoration(
                    color: widget.active
                        ? AppColors.mintSage
                        : (_hovered
                            ? Colors.white.withValues(alpha: 0.09)
                            : Colors.transparent),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: widget.showLabel
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.active ? widget.activeIcon : widget.icon,
                        size: 20,
                        color: widget.active
                            ? AppColors.obsidian
                            : Colors.white.withValues(alpha: 0.86),
                      ),
                      if (widget.showLabel) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.label,
                            style: AppTypography.labelLarge.copyWith(
                              fontSize: 13.5,
                              fontWeight: widget.active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: widget.active
                                  ? AppColors.obsidian
                                  : Colors.white.withValues(alpha: 0.90),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Left edge active pill indicator
                AnimatedContainer(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  width: 3.5,
                  height: widget.active ? 22 : 0,
                  decoration: const BoxDecoration(
                    color: AppColors.mintSage,
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.showLabel) return content;
    return Tooltip(
      message: widget.label,
      preferBelow: false,
      child: content,
    );
  }
}
