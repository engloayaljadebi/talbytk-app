import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:talbytk/core/theme/app_radius.dart';
import 'package:talbytk/core/theme/app_spacing.dart';
import 'package:talbytk/core/widgets/app_card.dart';

import '../../domain/entities/selected_location.dart';
import '../controllers/map_location_picker_controller.dart';
import '../providers/location_providers.dart';

/// Full-screen OpenStreetMap location picker with a fixed center pin.
final class MapLocationPickerPage extends ConsumerStatefulWidget {
  const MapLocationPickerPage({
    super.key,
    this.initialLocation,
  });

  final SelectedLocation? initialLocation;

  @override
  ConsumerState<MapLocationPickerPage> createState() =>
      _MapLocationPickerPageState();
}

final class _MapLocationPickerPageState
    extends ConsumerState<MapLocationPickerPage> {
  late final MapController _mapController;
  late final MapLocationPickerController _controller;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _controller = MapLocationPickerController(
      reverseGeocodeUseCase: ref.read(reverseGeocodeUseCaseProvider),
      deviceLocationService: ref.read(deviceLocationServiceProvider),
      initialLatitude: widget.initialLocation?.latitude,
      initialLongitude: widget.initialLocation?.longitude,
    );
    _controller.addListener(_onControllerChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _controller.initialize(
        hasInitialSelection: widget.initialLocation != null,
      );
      if (mounted) {
        _moveMapToControllerCenter();
      }
    });
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _moveMapToControllerCenter() {
    _mapController.move(
      LatLng(_controller.centerLatitude, _controller.centerLongitude),
      15.5,
    );
  }

  Future<void> _onMyLocationPressed() async {
    final moved = await _controller.moveToCurrentLocation();
    if (mounted && moved) {
      _moveMapToControllerCenter();
    }
  }

  void _onConfirmPressed() {
    if (!_controller.canConfirm) {
      return;
    }
    Navigator.of(context).pop(_controller.currentSelection);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final userAgent = ref.watch(osmTileUserAgentProvider);
    final selection = _controller.currentSelection;
    final isOutsideYemen = _controller.isOutsideYemen;

    return Scaffold(
      appBar: AppBar(
        title: const Text('حدد موقع نشاطك على الخريطة'),
      ),
      body: Stack(
        children: [
          FlutterMap(
            key: const ValueKey('location-picker-map'),
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(
                _controller.centerLatitude,
                _controller.centerLongitude,
              ),
              initialZoom: 14.5,
              minZoom: 5,
              maxZoom: 19,
              onMapEvent: (event) {
                if (event is MapEventMoveStart) {
                  _controller.onCameraMoveStarted();
                } else if (event is MapEventMoveEnd) {
                  final center = event.camera.center;
                  _controller.onCameraIdle(center.latitude, center.longitude);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.talbytk.app',
                tileProvider: NetworkTileProvider(
                  headers: <String, String>{'User-Agent': userAgent},
                ),
              ),
            ],
          ),

          // Visible OpenStreetMap attribution required by OSM tile policy.
          Positioned(
            top: _controller.noticeMessage != null ? 72 : AppSpacing.sm,
            right: AppSpacing.sm,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  child: Text(
                    '© OpenStreetMap contributors',
                    key: const ValueKey('location-picker-attribution'),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Fixed center pin (offset slightly upward so tip sits on exact center).
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -18),
                child: Icon(
                  Icons.location_pin,
                  size: 46,
                  color: isOutsideYemen ? colors.error : colors.primary,
                  shadows: const [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Optional notice banner (permission denied / GPS disabled).
          if (_controller.noticeMessage != null)
            Positioned(
              top: AppSpacing.md,
              left: AppSpacing.md,
              right: AppSpacing.md,
              child: Material(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: colors.onSecondaryContainer,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _controller.noticeMessage!,
                          key: const ValueKey('location-picker-notice'),
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: colors.onSecondaryContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // My Location FAB + Bottom Confirmation Card.
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FloatingActionButton.extended(
                    key: const ValueKey('location-picker-my-location'),
                    heroTag: 'location-picker-my-location',
                    onPressed: _controller.isLocating
                        ? null
                        : _onMyLocationPressed,
                    icon: _controller.isLocating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                    label: const Text('موقعي الحالي'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.mdPlus),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_controller.isResolving)
                          const Row(
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: AppSpacing.sm),
                              Expanded(child: Text('جارٍ استخراج العنوان...')),
                            ],
                          )
                        else if (_controller.errorMessage != null) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                color: colors.error,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  _controller.errorMessage!,
                                  key: const ValueKey('location-picker-error'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: colors.error),
                                ),
                              ),
                            ],
                          ),
                          if (_controller.canRetry)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                key: const ValueKey('location-picker-retry'),
                                onPressed: _controller.retryReverseGeocode,
                                icon: const Icon(Icons.refresh, size: 18),
                                label: const Text('إعادة المحاولة'),
                              ),
                            ),
                        ] else ...[
                          Text(
                            selection.formattedSummary,
                            key: const ValueKey('location-picker-address'),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          if (selection.needsManualAddress && !isOutsideYemen)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                'قد تحتاج لاختيار المحافظة أو المدينة يدوياً بعد التأكيد.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                              ),
                            ),
                        ],
                        if (isOutsideYemen) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'الموقع المحدد خارج اليمن. يرجى تحريك الدبوس إلى موقع داخل اليمن.',
                            key: const ValueKey('location-picker-outside-yemen'),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: colors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        FilledButton(
                          key: const ValueKey('location-picker-confirm'),
                          onPressed: _controller.canConfirm
                              ? _onConfirmPressed
                              : null,
                          child: const Text('تأكيد الموقع'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
