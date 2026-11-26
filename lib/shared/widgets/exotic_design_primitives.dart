import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'kindred_premium_sidebar.dart';

/// Crisp 4-point geometric mark for Kindred Path.
class FourPointSparkle extends StatelessWidget {
  final double size;
  final Color color;
  final bool filled;

  const FourPointSparkle({
    super.key,
    this.size = 16,
    this.color = AppColors.obsidian,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SparklePainter(color: color, filled: filled),
    );
  }
}

class _SparklePainter extends CustomPainter {
  final Color color;
  final bool filled;

  _SparklePainter({required this.color, required this.filled});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    final path = Path()
      ..moveTo(cx, 0)
      ..quadraticBezierTo(cx, cy, w, cy)
      ..quadraticBezierTo(cx, cy, cx, h)
      ..quadraticBezierTo(cx, cy, 0, cy)
      ..quadraticBezierTo(cx, cy, cx, 0)
      ..close();

    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}

/// Subtle architectural dashed grid backdrop.
class DashedGridBackground extends StatelessWidget {
  final Widget child;
  final bool showSparkles;

  const DashedGridBackground({
    super.key,
    required this.child,
    this.showSparkles = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _DashedGridPainter(showSparkles: showSparkles),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DashedGridPainter extends CustomPainter {
  final bool showSparkles;

  _DashedGridPainter({required this.showSparkles});

  @override
  void paint(Canvas canvas, Size size) {
    const step = 52.0;
    const dashLen = 4.0;
    const gapLen = 5.0;

    final linePaint = Paint()
      ..color = AppColors.gridLine
      ..strokeWidth = 1.0;

    for (double x = step; x < size.width; x += step) {
      double y = 0;
      while (y < size.height) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x, (y + dashLen).clamp(0, size.height)),
          linePaint,
        );
        y += dashLen + gapLen;
      }
    }

    for (double y = step; y < size.height; y += step) {
      double x = 0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, y),
          Offset((x + dashLen).clamp(0, size.width), y),
          linePaint,
        );
        x += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedGridPainter oldDelegate) =>
      oldDelegate.showSparkles != showSparkles;
}

/// Tactile action tile with continuous rounded corners and crisp 1.25px obsidian border.
class NotchedAccentTile extends StatelessWidget {
  final Widget child;
  final Color backgroundColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double? height;

  const NotchedAccentTile({
    super.key,
    required this.child,
    this.backgroundColor = AppColors.warmApricot,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.onTap,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.obsidian, width: 1.25),
      ),
      child: child,
    );

    if (onTap == null) return tile;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: tile,
      ),
    );
  }
}

/// Obsidian summary card nestled inside a Soft Mint (#E1F5D6) container.
class ObsidianHeroCard extends StatelessWidget {
  final String eyebrow;
  final String metric;
  final String badgeText;
  final String bottomLeft;
  final String bottomRight;
  final Widget? footerRow;

  const ObsidianHeroCard({
    super.key,
    required this.eyebrow,
    required this.metric,
    required this.badgeText,
    required this.bottomLeft,
    required this.bottomRight,
    this.footerRow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.mintSage,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.obsidian, width: 1.25),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            decoration: BoxDecoration(
              color: AppColors.obsidian,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 13.5,
                    color: const Color(0xFFC6CCD2),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      metric,
                      style: AppTypography.displayLarge.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mintSage.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badgeText,
                        style: AppTypography.labelMedium.copyWith(
                          fontSize: 12,
                          color: AppColors.mintSage,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        bottomLeft,
                        style: AppTypography.caption.copyWith(
                          fontSize: 12.5,
                          color: const Color(0xFFB5BCC2),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      bottomRight,
                      style: AppTypography.caption.copyWith(
                        fontSize: 12.5,
                        color: const Color(0xFFC6CCD2),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (footerRow != null) ...[
            const SizedBox(height: 12),
            footerRow!,
          ],
        ],
      ),
    );
  }
}

/// Wraps the app in the Warm Apricot (#FAA65C) showcase frame on desktop/tablet
/// with the sleek vertical KindredPremiumSidebar rail on the left,
/// while keeping mobile viewports clean with an accessible slide-out rail.
class ExoticAppFrame extends StatefulWidget {
  final Widget child;
  final String currentLocation;
  final VoidCallback? onBrandTap;
  final VoidCallback? onPrimaryAction;
  final String primaryActionLabel;
  final bool showTopNav;
  final bool isLoggedIn;

  const ExoticAppFrame({
    super.key,
    required this.child,
    this.currentLocation = '/',
    this.onBrandTap,
    this.onPrimaryAction,
    this.primaryActionLabel = 'Settings',
    this.showTopNav = true,
    this.isLoggedIn = true,
  });

  @override
  State<ExoticAppFrame> createState() => _ExoticAppFrameState();
}

class _ExoticAppFrameState extends State<ExoticAppFrame> {
  final GlobalKey<ScaffoldState> _mobileScaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 580;
    final isDesktop = width >= 860;

    if (!isWide) {
      return Scaffold(
        key: _mobileScaffoldKey,
        backgroundColor: AppColors.white,
        drawer: widget.isLoggedIn
            ? Drawer(
                width: 224,
                backgroundColor: Colors.transparent,
                elevation: 0,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: KindredPremiumSidebar(
                    currentLocation: widget.currentLocation,
                    onBrandTap: widget.onBrandTap,
                    onCloseDrawer: () =>
                        _mobileScaffoldKey.currentState?.closeDrawer(),
                  ),
                ),
              )
            : null,
        body: DashedGridBackground(
          child: Stack(
            children: [
              Positioned.fill(child: widget.child),
              if (widget.isLoggedIn)
                Positioned(
                  left: 0,
                  bottom: 104,
                  child: SafeArea(
                    child: Semantics(
                      button: true,
                      label: 'Open navigation sidebar',
                      child: GestureDetector(
                        onTap: () =>
                            _mobileScaffoldKey.currentState?.openDrawer(),
                        child: Container(
                          width: 18,
                          height: 46,
                          decoration: const BoxDecoration(
                            color: Color(0xFF141618),
                            borderRadius: BorderRadius.horizontal(
                              right: Radius.circular(12),
                            ),
                          ),
                          child: const Icon(
                            Icons.chevron_right_rounded,
                            size: 15,
                            color: AppColors.mintSage,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.warmApricot,
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 28 : 14,
          vertical: isDesktop ? 20 : 14,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1220),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.obsidian, width: 1.4),
                boxShadow: AppColors.showcaseFrameShadow,
              ),
              clipBehavior: Clip.antiAlias,
              child: DashedGridBackground(
                child: Row(
                  children: [
                    if (widget.showTopNav && widget.isLoggedIn)
                      RepaintBoundary(
                        child: KindredPremiumSidebar(
                          currentLocation: widget.currentLocation,
                          onBrandTap: widget.onBrandTap,
                        ),
                      ),
                    Expanded(
                      child: RepaintBoundary(child: widget.child),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
