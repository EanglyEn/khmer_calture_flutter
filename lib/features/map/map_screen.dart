import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:khmer_calture/app/navigation.dart';
import 'package:khmer_calture/core/layout/layout.dart';
import 'package:khmer_calture/core/theme/theme.dart';
import 'package:khmer_calture/core/widgets/item_photo.dart';
import 'package:khmer_calture/core/widgets/screen_top_bar.dart';
import 'package:khmer_calture/core/widgets/styled_card.dart';
import 'package:khmer_calture/data/app_state.dart';
import 'package:khmer_calture/data/models.dart';
import 'package:khmer_calture/l10n/localized.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key, this.showTopBar = true});

  final bool showTopBar;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = context.s;
    final nav = ref.read(navigatorProvider.notifier);
    final placed = ref.watch(appStateProvider).items.where((i) => i.location != null).toList();
    final selected = placed.where((i) => i.id == _selectedId).firstOrNull;
    final points = [for (final i in placed) LatLng(i.location!.latitude, i.location!.longitude)];

    return Column(
      children: [
        if (widget.showTopBar)
          ScreenTopBar(title: s.mapTitle, subtitle: s.mapSubtitle(placed.length), onBack: nav.goBack),
        Expanded(
          child: ClipRect(
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: const LatLng(12.7, 104.9),
                    initialZoom: 7,
                    minZoom: 5,
                    initialCameraFit: points.isEmpty
                        ? null
                        : CameraFit.bounds(bounds: LatLngBounds.fromPoints(points), padding: const EdgeInsets.all(48)),
                    onTap: (_, _) => setState(() => _selectedId = null),
                    interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.eangly.khmer_calture',
                    ),
                    MarkerLayer(
                      markers: [
                        for (final item in placed)
                          Marker(
                            point: LatLng(item.location!.latitude, item.location!.longitude),
                            width: 36,
                            height: 36,
                            alignment: Alignment.topCenter,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedId = item.id),
                              child: SvgPicture.asset(
                                'assets/images/map_pin.svg',
                                colorFilter: ColorFilter.mode(t.colorScheme.primary, BlendMode.srcIn),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: t.colorScheme.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(s.mapDataCredit, style: t.textTheme.labelSmall),
                  ),
                ),
                if (selected != null)
                  Positioned(
                    left: 16,
                    right: MediaQuery.sizeOf(context).width >= wideLayoutMinWidth ? null : 16,
                    width: MediaQuery.sizeOf(context).width >= wideLayoutMinWidth ? 420 : null,
                    bottom: bottomListPadding(context, 16),
                    child: _SelectedPlace(item: selected, onTap: () => nav.openDetail(selected.id, fromList: false)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SelectedPlace extends StatelessWidget {
  const _SelectedPlace({required this.item, required this.onTap});

  final CulturalItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final k = KhmerTheme.of(context).style;
    return StyledCard(
      onTap: onTap,
      radius: k.cornerMedium,
      color: cardColor(context).withValues(alpha: 1),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(k.cornerSmall),
            child: SizedBox(width: 72, height: 72, child: ItemPhoto(item: item, fallbackIconSize: 40)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.localTitle(context),
                  style: t.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  item.otherTitle(context),
                  style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary),
                  maxLines: 1,
                ),
                Text(
                  item.localShortDescription(context),
                  style: t.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, semanticLabel: context.s.open),
        ],
      ),
    );
  }
}
