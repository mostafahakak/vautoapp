import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:gap/gap.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/loading.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';

double? _parseCoordLoose(String? raw) {
  if (raw == null) return null;
  var s = raw.trim();
  if (s.isEmpty) return null;
  s = s.replaceAll('−', '-');
  // Keep only the first signed numeric token (dashboard sometimes stores extra text).
  final m = RegExp(r'[-+]?\d+(?:[.,]\d+)?').firstMatch(s);
  if (m != null) {
    s = m.group(0) ?? s;
  }
  // "30,0444" or "30.0444"
  if (s.contains(',') && !s.contains('.')) s = s.replaceAll(',', '.');
  return double.tryParse(s.replaceAll(RegExp(r'\s'), ''));
}

/// Extracts lat/lng from common Google Maps URLs when dashboard fields are empty.
LatLng? _latLngFromMapsUrl(String? url) {
  if (url == null || url.trim().isEmpty) return null;
  final raw = url.trim();
  final decoded = Uri.decodeFull(raw);

  LatLng? parsePair(String a, String b) {
    final lat = _parseCoordLoose(a);
    final lng = _parseCoordLoose(b);
    if (lat == null || lng == null) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return LatLng(lat, lng);
  }

  LatLng? fromRegex(String input, RegExp rx) {
    final m = rx.firstMatch(input);
    if (m == null) return null;
    final g1 = m.group(1);
    final g2 = m.group(2);
    if (g1 == null || g2 == null) return null;
    return parsePair(g1, g2);
  }

  final atLatLng = fromRegex(
      decoded, RegExp(r'@([-+]?\d+(?:[.,]\d+)?),([-+]?\d+(?:[.,]\d+)?)'));
  if (atLatLng != null) return atLatLng;

  for (final text in [raw, decoded]) {
    final qLatLng = fromRegex(
        text,
        RegExp(
            r'[?&](?:q|query|ll|daddr)=([-+]?\d+(?:[.,]\d+)?)(?:%2C|,|\+)+([-+]?\d+(?:[.,]\d+)?)'));
    if (qLatLng != null) return qLatLng;
  }

  final d3 = RegExp(r'!3d([-+]?\d+(?:[.,]\d+)?)').firstMatch(decoded);
  final d4 = RegExp(r'!4d([-+]?\d+(?:[.,]\d+)?)').firstMatch(decoded);
  if (d3 != null && d4 != null) {
    final viaD = parsePair(d3.group(1) ?? '', d4.group(1) ?? '');
    if (viaD != null) return viaD;
  }

  // Fallback: pick first plausible lat,lng pair in the full text.
  final anyPair = RegExp(r'([-+]?\d+(?:[.,]\d+)?)[,\s]+([-+]?\d+(?:[.,]\d+)?)')
      .allMatches(decoded);
  for (final m in anyPair) {
    final ll = parsePair(m.group(1) ?? '', m.group(2) ?? '');
    if (ll != null) return ll;
  }

  return null;
}

LatLng? _branchLatLng(BranchData b) {
  var lat = _parseCoordLoose(b.latitude);
  var lng = _parseCoordLoose(b.langitude);
  if (lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180) {
    return LatLng(lat, lng);
  }
  final fromLink = _latLngFromMapsUrl(b.mapsUrl);
  if (fromLink != null) return fromLink;
  // Some datasets store swapped columns; try reverse if plausible.
  lat = _parseCoordLoose(b.langitude);
  lng = _parseCoordLoose(b.latitude);
  if (lat != null && lng != null && lat.abs() <= 90 && lng.abs() <= 180) {
    return LatLng(lat, lng);
  }
  return null;
}

/// Prefer share/maps link from dashboard; then coordinates; then name search.
Future<void> openBranchMaps(BranchData b) async {
  final maps = b.mapsUrl?.trim();
  if (maps != null && maps.isNotEmpty) {
    var uri = Uri.tryParse(maps);
    if (uri != null && !uri.hasScheme) {
      uri = Uri.tryParse('https://$maps');
    }
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
  }
  final ll = _branchLatLng(b);
  if (ll != null) {
    final dirUri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${ll.latitude},${ll.longitude}');
    if (await canLaunchUrl(dirUri)) {
      await launchUrl(dirUri, mode: LaunchMode.externalApplication);
    }
    return;
  }
  final q = Uri.encodeComponent('${b.name} ${b.address}');
  final searchUri =
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$q');
  if (await canLaunchUrl(searchUri)) {
    await launchUrl(searchUri, mode: LaunchMode.externalApplication);
  }
}

const LatLng _kDefaultMapCenter = LatLng(30.0444, 31.2357);

class FindUsBranchesScreen extends HookWidget {
  const FindUsBranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final branches = useSelector<List<BranchData>>((s) => s.volvoData.branches);
    final loaded = useState(false);

    useEffect(() {
      unawaited(
        Future(() async {
          await dispatch(FetchBranchesAction());
          loaded.value = true;
        }),
      );
      return null;
    }, const []);

    final points = branches.map(_branchLatLng).whereType<LatLng>().toList();
    final mapCenter = points.isEmpty
        ? _kDefaultMapCenter
        : LatLng(
            points.map((p) => p.latitude).reduce((a, b) => a + b) /
                points.length,
            points.map((p) => p.longitude).reduce((a, b) => a + b) /
                points.length,
          );

    final mapController = useMemoized(MapController.new, const []);
    final fitSignature = branches
        .map((b) => '${b.id}|${b.latitude}|${b.langitude}|${b.mapsUrl ?? ''}')
        .join('~');

    void fitMapToBranches() {
      final pts = branches.map(_branchLatLng).whereType<LatLng>().toList();
      if (pts.isEmpty) return;
      try {
        if (pts.length == 1) {
          mapController.move(pts.first, 14);
        } else {
          mapController.fitBounds(
            LatLngBounds.fromPoints(pts),
            options: const FitBoundsOptions(
              padding: EdgeInsets.fromLTRB(28, 28, 28, 28),
              maxZoom: 16,
            ),
          );
        }
      } catch (_) {}
    }

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        fitMapToBranches();
      });
      return null;
    }, [fitSignature]);

    final branchesWithPins =
        branches.where((b) => _branchLatLng(b) != null).length;

    return Scaffold(
      backgroundColor: backGroundColor,
      appBar: CustomAppBar(title: translate(context, 'app_title_find_us')),
      body: !loaded.value
          ? const Center(child: LoadingWidget())
          : branches.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: TextUtils(
                      textAlign: TextAlign.center,
                      truncate: false,
                      text: translate(context, 'find_us_no_branches'),
                      style: TextStyles.bodyMedium(),
                    ),
                  ),
                )
              : CustomScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 20,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    kVolvoPrimaryBlue,
                                    Color.lerp(kVolvoPrimaryBlue, secondryColor,
                                            0.35)!
                                        .withValues(alpha: 0.95),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: shadow1,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextUtils(
                                    text: translate(context, 'find_us_centers'),
                                    style: TextStyles.h1Bold(
                                      size: 22,
                                      color: whiteColor,
                                    ),
                                  ),
                                  const Gap(10),
                                  TextUtils(
                                    truncate: false,
                                    text: translate(context, 'find_us_intro'),
                                    style: TextStyles.bodyMedium(
                                      size: 14,
                                      color: Color.lerp(
                                        whiteColor,
                                        primaryLightColor,
                                        0.25,
                                      )!,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Gap(20),
                            TextUtils(
                              text: translate(context, 'find_us_map_heading'),
                              style: TextStyles.subtitleMedium(
                                size: 15,
                                color: secondryColor,
                              ),
                            ),
                            const Gap(6),
                            if (branches.isNotEmpty &&
                                branchesWithPins < branches.length)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: TextUtils(
                                  truncate: false,
                                  text: translate(
                                      context, 'find_us_map_partial_pins'),
                                  style: TextStyles.caption(
                                    size: 11,
                                    color: captionTextColor,
                                  ),
                                ),
                              ),
                            Container(
                              height: 260,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: shadow1,
                                border: Border.all(color: greyLightColor),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: FlutterMap(
                                mapController: mapController,
                                options: MapOptions(
                                  center: mapCenter,
                                  zoom: points.length <= 1 ? 12 : 10,
                                  minZoom: 8,
                                  maxZoom: 18,
                                  onMapReady: fitMapToBranches,
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate:
                                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                    userAgentPackageName: 'com.vauto.io',
                                  ),
                                  if (points.isNotEmpty)
                                    MarkerLayer(
                                      markers: [
                                        for (var i = 0;
                                            i < branches.length;
                                            i++)
                                          if (_branchLatLng(branches[i]) !=
                                              null)
                                            Marker(
                                              point:
                                                  _branchLatLng(branches[i])!,
                                              width: 44,
                                              height: 44,
                                              builder: (ctx) => Container(
                                                decoration: BoxDecoration(
                                                  color: whiteColor,
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: primaryColor
                                                          .withValues(
                                                              alpha: 0.35),
                                                      blurRadius: 8,
                                                      offset:
                                                          const Offset(0, 2),
                                                    ),
                                                  ],
                                                ),
                                                child: Icon(
                                                  Icons.location_on_rounded,
                                                  color: primaryColor,
                                                  size: 32,
                                                ),
                                              ),
                                            ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            const Gap(28),
                            Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const Gap(10),
                                TextUtils(
                                  text: translate(
                                      context, 'find_us_list_heading'),
                                  style: TextStyles.h1Bold(size: 18),
                                ),
                              ],
                            ),
                            const Gap(6),
                            TextUtils(
                              text: translate(context, 'find_us_list_subtitle'),
                              style: TextStyles.caption(
                                size: 12,
                                color: captionTextColor,
                              ),
                            ),
                            const Gap(16),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final b = branches[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _BranchLocationCard(branch: b),
                            );
                          },
                          childCount: branches.length,
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _BranchLocationCard extends StatelessWidget {
  const _BranchLocationCard({required this.branch});

  final BranchData branch;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: whiteColor,
      elevation: 0,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openBranchMaps(branch),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: greyLightColor),
            boxShadow: shadow1,
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: primaryLightColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.store_mall_directory_outlined,
                    color: primaryColor,
                    size: 26,
                  ),
                ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextUtils(
                        text: branch.name,
                        style: TextStyles.subtitleMedium(size: 17),
                      ),
                      const Gap(6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.place_outlined,
                              size: 16,
                              color: captionTextColor,
                            ),
                          ),
                          const Gap(6),
                          Expanded(
                            child: TextUtils(
                              truncate: false,
                              text: branch.address,
                              style: TextStyles.caption(
                                size: 13,
                                color: primaryTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (branch.description.trim().isNotEmpty) ...[
                        const Gap(8),
                        TextUtils(
                          truncate: false,
                          text: branch.description.trim(),
                          style: TextStyles.caption(size: 12),
                        ),
                      ],
                      const Gap(14),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            backgroundColor:
                                primaryColor.withValues(alpha: 0.08),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => openBranchMaps(branch),
                          icon: const Icon(Icons.map_outlined, size: 20),
                          label: TextUtils(
                            text: translate(context, 'find_us_google_maps'),
                            style: TextStyles.subtitleMedium(
                                color: primaryColor, size: 14),
                          ),
                        ),
                      ),
                    ],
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
