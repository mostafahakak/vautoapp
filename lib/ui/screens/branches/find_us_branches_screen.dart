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

bool _pairIsValid(double? lat, double? lng) {
  if (lat == null || lng == null) return false;
  if (lat.abs() > 90 || lng.abs() > 180) return false;
  if (lat.abs() < 0.0001 && lng.abs() < 0.0001) return false;
  return true;
}

class _BranchPin {
  const _BranchPin({required this.branch, required this.point});

  final BranchData branch;
  final LatLng point;
}

List<_BranchPin> _branchPins(List<BranchData> branches) {
  final out = <_BranchPin>[];
  for (final b in branches) {
    final ll = _branchLatLng(b);
    if (ll != null) out.add(_BranchPin(branch: b, point: ll));
  }
  return out;
}

/// Extracts lat/lng from common Google Maps URLs when dashboard fields are empty.
LatLng? _latLngFromMapsUrl(String? url) {
  if (url == null || url.trim().isEmpty) return null;
  final raw = url.trim();
  final decoded = Uri.decodeFull(raw);

  LatLng? parsePair(String a, String b) {
    final lat = _parseCoordLoose(a);
    final lng = _parseCoordLoose(b);
    if (!_pairIsValid(lat, lng)) return null;
    return LatLng(lat!, lng!);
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
  // Prefer the dashboard Google Maps link — it is usually the most accurate source.
  final fromLink = _latLngFromMapsUrl(b.mapsUrl);
  if (fromLink != null) return fromLink;

  var lat = _parseCoordLoose(b.latitude);
  var lng = _parseCoordLoose(b.langitude);
  if (_pairIsValid(lat, lng)) {
    return LatLng(lat!, lng!);
  }
  lat = _parseCoordLoose(b.langitude);
  lng = _parseCoordLoose(b.latitude);
  if (_pairIsValid(lat, lng)) {
    return LatLng(lat!, lng!);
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
const double _kBranchMapZoom = 13;

class FindUsBranchesScreen extends HookWidget {
  const FindUsBranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final branches = useSelector<List<BranchData>>((s) => s.volvoData.branches);
    final loaded = useState(false);
    final scrollController = useScrollController();
    final mapSectionKey = useMemoized(GlobalKey.new, const []);

    useEffect(() {
      unawaited(
        Future(() async {
          await dispatch(FetchBranchesAction());
          loaded.value = true;
        }),
      );
      return null;
    }, const []);

    final fitSignature = branches
        .map((b) => '${b.id}|${b.latitude}|${b.langitude}|${b.mapsUrl ?? ''}')
        .join('~');
    final branchPins = useMemoized(() => _branchPins(branches), [fitSignature]);
    final primaryPin = branchPins.isNotEmpty ? branchPins.first : null;
    final mapCenter = primaryPin?.point ?? _kDefaultMapCenter;

    final mapController = useMemoized(MapController.new, const []);
    final selectedBranchId = useState<int?>(null);
    final mapReady = useState(false);

    void initMapOnFirstBranch() {
      if (primaryPin == null) return;
      selectedBranchId.value = primaryPin.branch.id;
      try {
        mapController.move(primaryPin.point, _kBranchMapZoom);
      } catch (_) {}
    }

    void focusBranchOnMap(BranchData b, {bool scrollToMap = false}) {
      _BranchPin? pin;
      for (final p in branchPins) {
        if (p.branch.id == b.id) {
          pin = p;
          break;
        }
      }
      if (pin == null) return;
      selectedBranchId.value = b.id;
      try {
        mapController.move(pin.point, _kBranchMapZoom + 1.5);
      } catch (_) {}
      if (scrollToMap) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final ctx = mapSectionKey.currentContext;
          if (ctx != null) {
            Scrollable.ensureVisible(
              ctx,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    }

    useEffect(() {
      if (!mapReady.value || primaryPin == null) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        initMapOnFirstBranch();
      });
      return null;
    }, [fitSignature, mapReady.value, primaryPin?.branch.id]);

    final branchesWithPins = branchPins.length;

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
                  controller: scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        key: mapSectionKey,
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
                                  zoom: _kBranchMapZoom,
                                  minZoom: 5,
                                  maxZoom: 18,
                                  onMapReady: () {
                                    mapReady.value = true;
                                    initMapOnFirstBranch();
                                  },
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate:
                                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                    userAgentPackageName: 'com.vauto.io',
                                  ),
                                  MarkerLayer(
                                    markers: [
                                      for (final pin in branchPins)
                                        Marker(
                                          point: pin.point,
                                          width: 36,
                                          height: 36,
                                          builder: (ctx) => GestureDetector(
                                            onTap: () => focusBranchOnMap(
                                              pin.branch,
                                            ),
                                            child: Icon(
                                              Icons.location_on,
                                              size: 36,
                                              color: selectedBranchId.value ==
                                                      pin.branch.id
                                                  ? primaryColor
                                                  : primaryColor
                                                      .withValues(alpha: 0.85),
                                              shadows: const [
                                                Shadow(
                                                  blurRadius: 4,
                                                  color: Colors.black26,
                                                ),
                                              ],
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
                              child: _BranchLocationCard(
                                branch: b,
                                onFocusMap: () {
                                  final hasPin =
                                      branchPins.any((p) => p.branch.id == b.id);
                                  if (hasPin) {
                                    focusBranchOnMap(b, scrollToMap: true);
                                  } else {
                                    unawaited(openBranchMaps(b));
                                  }
                                },
                              ),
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
  const _BranchLocationCard({
    required this.branch,
    required this.onFocusMap,
  });

  final BranchData branch;
  final VoidCallback onFocusMap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: whiteColor,
      elevation: 0,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onFocusMap,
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
