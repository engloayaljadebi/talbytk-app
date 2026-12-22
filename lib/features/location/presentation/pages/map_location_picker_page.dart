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
    extends ConsumerState<MapLocationPickerPage>
    with WidgetsBindingObserver {
  late final MapController _mapController;
  late final MapLocationPickerController _controller;
  bool _awaitingSettingsReturn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
        onCameraMoveRequested: (lat, lng) {
          if (mounted) {
            _mapController.move(LatLng(lat, lng), 15.5);
          }
        },
      );
      if (!mounted || widget.initialLocation != null) {
        return;
      }
      if (_controller.needsEnableLocationService) {
        await _promptEnableLocationService();
      } else if (_controller.needsOpenAppSettings) {
        await _promptOpenAppSettings();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _awaitingSettingsReturn) {
      _awaitingSettingsReturn = false;
      _onMyLocationPressed(showDialogIfOff: false);
    }
  }

  void _onControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _onMyLocationPressed({bool showDialogIfOff = true}) async {
    await _controller.moveToCurrentLocation(
      onCameraMoveRequested: (lat, lng) {
        if (mounted) {
          _mapController.move(LatLng(lat, lng), 15.5);
        }
      },
    );
    if (!mounted || !showDialogIfOff) {
      return;
    }
    if (_controller.needsEnableLocationService) {
      await _promptEnableLocationService();
    } else if (_controller.needsOpenAppSettings) {
      await _promptOpenAppSettings();
    }
  }

  Future<void> _promptEnableLocationService() async {
    final shouldOpen = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تشغيل خدمة الموقع'),
        content: const Text(
          'خدمة الموقع (GPS) مغلقة حالياً. شغّلها لتحديد موقع نشاطك تلقائياً، أو واصل التحريك يدوياً على الخريطة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('لاحقاً'),
          ),
          FilledButton(
            key: const ValueKey('location-dialog-enable-gps'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('تشغيل الموقع'),
          ),
        ],
      ),
    );
    if (shouldOpen == true && mounted) {
      _awaitingSettingsReturn = true;
      await _controller.openLocationSettings();
    }
  }

  Future<void> _promptOpenAppSettings() async {
    final shouldOpen = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إذن الموقع مطلوب'),
        content: const Text(
          'تم رفض إذن الموقع بشكل دائم. افتح إعدادات التطبيق لتفعيل الإذن، أو واصل التحريك يدوياً على الخريطة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('لاحقاً'),
          ),
          FilledButton(
            key: const ValueKey('location-dialog-open-settings'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('فتح الإعدادات'),
          ),
        ],
      ),
    );
    if (shouldOpen == true && mounted) {
      _awaitingSettingsReturn = true;
      await _controller.openAppSettings();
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
    WidgetsBinding.instance.removeObserver(this);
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
              onPositionChanged: (camera, hasGesture) {
                if (!hasGesture) {
                  return;
                }
                final center = camera.center;
                _controller.onPositionChanged(
                  center.latitude,
                  center.longitude,
                );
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
                      if (_controller.needsEnableLocationService)
                        TextButton(
                          key: const ValueKey('location-banner-enable-gps'),
                          onPressed: () async {
                            _awaitingSettingsReturn = true;
                            await _controller.openLocationSettings();
                          },
                          child: const Text('تشغيل'),
                        )
                      else if (_controller.needsOpenAppSettings)
                        TextButton(
                          key: const ValueKey('location-banner-open-settings'),
                          onPressed: () async {
                            _awaitingSettingsReturn = true;
                            await _controller.openAppSettings();
                          },
                          child: const Text('الإعدادات'),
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
                        if (_controller.isResolving || _controller.isDebouncing)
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
                                .labelMedium
                                ?.copyWith(color: colors.error),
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
