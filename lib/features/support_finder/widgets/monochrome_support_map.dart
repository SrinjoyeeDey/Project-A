import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../data/demo_specialists_data.dart';

/// Real interactive geographical map powered by `flutter_map` and OpenStreetMap / CARTO Positron
/// light raster tiles, styled cleanly to match Kindred Path's black, white & sage-green palette.
class MonochromeSupportMap extends StatefulWidget {
  final List<SupportListing> listings;
  final SupportListing? selectedListing;
  final DemoLocationPreset userArea;
  final ValueChanged<SupportListing> onSelectListing;
  final VoidCallback? onChangeAreaTap;
  final bool showAreaPill;

  const MonochromeSupportMap({
    super.key,
    required this.listings,
    required this.selectedListing,
    required this.userArea,
    required this.onSelectListing,
    this.onChangeAreaTap,
    this.showAreaPill = true,
  });

  @override
  State<MonochromeSupportMap> createState() => _MonochromeSupportMapState();
}

class _MonochromeSupportMapState extends State<MonochromeSupportMap> {
  final MapController _mapController = MapController();
  bool _useStandardOsmTiles = false;
  double _zoom = 13.0;

  @override
  void didUpdateWidget(covariant MonochromeSupportMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedListing != null &&
        widget.selectedListing?.id != oldWidget.selectedListing?.id) {
      _mapController.move(widget.selectedListing!.latLng, _zoom);
    } else if (widget.userArea.name != oldWidget.userArea.name) {
      _mapController.move(widget.userArea.latLng, _zoom);
    }
  }

  void _zoomBy(double delta) {
    final next = (_zoom + delta).clamp(10.0, 18.0);
    setState(() => _zoom = next);
    _mapController.move(_mapController.camera.center, next);
  }

  void _recenter() {
    final target = widget.selectedListing?.latLng ?? widget.userArea.latLng;
    setState(() => _zoom = 13.0);
    _mapController.move(target, 13.0);
  }

  @override
  Widget build(BuildContext context) {
    final initialCenter =
        widget.selectedListing?.latLng ?? widget.userArea.latLng;
    final tileUrl = _useStandardOsmTiles
        ? 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'
        : 'https://basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png';

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: initialCenter,
                initialZoom: _zoom,
                minZoom: 10.0,
                maxZoom: 18.0,
                backgroundColor: const Color(0xFFECECE7),
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onPositionChanged: (camera, hasGesture) {
                  _zoom = camera.zoom;
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: tileUrl,
                  userAgentPackageName: 'com.kindredpath.app',
                  maxZoom: 19,
                ),
                if (widget.selectedListing != null)
                  _SafeRouteOverlay(
                    from: widget.userArea.latLng,
                    to: widget.selectedListing!.latLng,
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.userArea.latLng,
                      width: 30,
                      height: 30,
                      child: _UserOriginDot(areaName: widget.userArea.name),
                    ),
                    ...widget.listings.map((item) {
                      final isSelected = widget.selectedListing?.id == item.id;
                      return Marker(
                        point: item.latLng,
                        width: isSelected ? 210 : 30,
                        height: isSelected ? 42 : 30,
                        alignment: isSelected
                            ? Alignment.centerLeft
                            : Alignment.center,
                        child: _MapMarkerPin(
                          listing: item,
                          isSelected: isSelected,
                          distanceLabel: item.distanceLabelFrom(widget.userArea),
                          onTap: () => widget.onSelectListing(item),
                        ),
                      );
                    }),
                  ],
                ),
                RichAttributionWidget(
                  alignment: AttributionAlignment.bottomLeft,
                  attributions: [
                    TextSourceAttribution(
                      _useStandardOsmTiles
                          ? 'OpenStreetMap contributors'
                          : 'OpenStreetMap contributors · CARTO',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Top-right floating map controls (Recenter, Zoom +, Zoom -, Tile style toggle)
          Positioned(
            top: 16,
            right: 16,
            child: Column(
              children: [
                _MapControlButton(
                  tooltip: 'Recenter map',
                  icon: Icons.my_location_rounded,
                  onTap: _recenter,
                ),
                const SizedBox(height: 8),
                _MapControlButton(
                  tooltip: 'Zoom in',
                  icon: Icons.add_rounded,
                  onTap: () => _zoomBy(1.0),
                ),
                const SizedBox(height: 8),
                _MapControlButton(
                  tooltip: 'Zoom out',
                  icon: Icons.remove_rounded,
                  onTap: () => _zoomBy(-1.0),
                ),
                const SizedBox(height: 8),
                _MapControlButton(
                  tooltip: _useStandardOsmTiles
                      ? 'Switch to Minimal Light Map'
                      : 'Switch to Standard OSM Map',
                  icon: Icons.layers_outlined,
                  onTap: () => setState(
                    () => _useStandardOsmTiles = !_useStandardOsmTiles,
                  ),
                ),
              ],
            ),
          ),

          // Top-left area pill
          if (widget.showAreaPill)
            Positioned(
              top: 16,
              left: 16,
              child: Semantics(
                button: true,
                label:
                    'Demo location: ${widget.userArea.name}. Tap to change.',
                child: Material(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  elevation: 2,
                  shadowColor: const Color(0x160E0F11),
                  child: InkWell(
                    onTap: widget.onChangeAreaTap,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 42),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFE0E2E0),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.near_me_outlined,
                            size: 16,
                            color: AppColors.obsidian,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            '${widget.userArea.name} (Demo)',
                            style: AppTypography.labelLarge.copyWith(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (widget.onChangeAreaTap != null) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 17,
                              color: AppColors.secondaryText,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Safe dashed route overlay using `MapCamera.of(context)` and `IgnorePointer`
/// to avoid `flutter_map` `PolylineLayer` multi-world hitTest infinite-loop assertions.
class _SafeRouteOverlay extends StatelessWidget {
  final LatLng from;
  final LatLng to;

  const _SafeRouteOverlay({required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final start = camera.latLngToScreenOffset(from);
    final end = camera.latLngToScreenOffset(to);

    if (!start.dx.isFinite ||
        !start.dy.isFinite ||
        !end.dx.isFinite ||
        !end.dy.isFinite) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _DashedRoutePainter(start: start, end: end),
        ),
      ),
    );
  }
}

class _DashedRoutePainter extends CustomPainter {
  final Offset start;
  final Offset end;

  _DashedRoutePainter({required this.start, required this.end});

  @override
  void paint(Canvas canvas, Size size) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    if (dx.abs() < 1 && dy.abs() < 1) return;

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(
        start.dx + dx * 0.5 + 14,
        start.dy + dy * 0.5 - 16,
        end.dx,
        end.dy,
      );

    final paint = Paint()
      ..color = AppColors.obsidian
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      double dist = 0;
      const dash = 5.0;
      const gap = 5.0;
      while (dist < metric.length) {
        final next = (dist + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoutePainter oldDelegate) =>
      oldDelegate.start != start || oldDelegate.end != end;
}

class _MapControlButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _MapControlButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          elevation: 2,
          shadowColor: const Color(0x160E0F11),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE0E2E0), width: 1),
              ),
              child: Icon(icon, size: 19, color: AppColors.obsidian),
            ),
          ),
        ),
      ),
    );
  }
}

class _UserOriginDot extends StatelessWidget {
  final String areaName;

  const _UserOriginDot({required this.areaName});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Selected area: $areaName',
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.obsidian.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: AppColors.obsidian,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 1.8),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapMarkerPin extends StatelessWidget {
  final SupportListing listing;
  final bool isSelected;
  final String distanceLabel;
  final VoidCallback onTap;

  const _MapMarkerPin({
    required this.listing,
    required this.isSelected,
    required this.distanceLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!isSelected) {
      return Semantics(
        button: true,
        selected: false,
        label: '${listing.name}, ${listing.specialisation}, $distanceLabel',
        child: GestureDetector(
          onTap: onTap,
          child: Center(
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.obsidian, width: 1.6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1E000000),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: AppColors.obsidian,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      selected: true,
      label:
          'Selected: ${listing.name}, ${listing.specialisation}, $distanceLabel',
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.mintSage.withValues(alpha: 0.82),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.obsidian, width: 1.2),
              ),
              child: const Center(
                child: Icon(
                  Icons.location_on_rounded,
                  size: 20,
                  color: AppColors.obsidian,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: const Color(0xFFD5D8D6), width: 1),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  listing.name,
                  style: AppTypography.labelLarge.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.obsidian,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
