import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/utils/locale_text.dart';

class MyServiceBookingsScreen extends HookWidget {
  const MyServiceBookingsScreen({super.key});

  static String _time12h(BuildContext context, String raw) {
    try {
      final parts = raw.split(':');
      if (parts.length < 2) return raw;
      final h = int.parse(parts[0].trim());
      var numStr = parts[1].replaceAll(RegExp(r'[^0-9]'), '');
      if (numStr.isEmpty) numStr = '0';
      if (numStr.length > 2) numStr = numStr.substring(0, 2);
      var mi = int.parse(numStr);
      if (mi > 59) mi = 59;
      final d = DateTime(2000, 1, 1, h, mi);
      final loc = Localizations.localeOf(context).toString();
      return DateFormat('h:mm a', loc).format(d);
    } catch (_) {
      return raw;
    }
  }

  static String _statusLabel(BuildContext context, String raw) {
    switch (raw) {
      case 'pending_confirmation':
        return translate(context, 'booking_status_pending_confirmation');
      case 'confirmed':
        return translate(context, 'booking_status_confirmed');
      case 'in_progress':
        return translate(context, 'booking_status_in_progress');
      case 'completed':
        return translate(context, 'booking_status_completed');
      case 'cancelled':
        return translate(context, 'booking_status_cancelled');
      default:
        return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final rows =
        useSelector<List<ServiceBookingData>>((s) => s.volvoData.serviceBookings);

    useEffect(() {
      dispatch(FetchServiceBookingsAction());
      return null;
    }, const []);

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_service_bookings')),
      body: RefreshIndicator(
        onRefresh: () async {
          dispatch(FetchServiceBookingsAction());
          await Future<void>.delayed(const Duration(milliseconds: 400));
        },
        child: rows.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 120),
                  TextUtils(
                    textAlign: TextAlign.center,
                    truncate: false,
                    text: translate(context, 'bookings_empty'),
                    style: TextStyles.bodyMedium(),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: rows.length,
                separatorBuilder: (_, __) => const Gap(12),
                itemBuilder: (context, i) {
                  final b = rows[i];
                  final services = b.services
                      .map((e) => localizedEnAr(context, e.name, e.nameAr))
                      .where((n) => n.isNotEmpty)
                      .join('، ');
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.branchName,
                            style: TextStyles.h1Bold(size: 16),
                          ),
                          const Gap(6),
                          Text(
                            translate(context, 'booking_slot_line')
                                .replaceAll('{date}', b.date)
                                .replaceAll(
                                  '{time}',
                                  MyServiceBookingsScreen._time12h(
                                      context, b.timeDisplay),
                                ),
                            style: TextStyles.bodyMedium(),
                          ),
                          const Gap(4),
                          Text(
                            '${b.carModel} · ${b.carPlate}',
                            style: TextStyles.captionMedium(),
                          ),
                          if (services.isNotEmpty) ...[
                            const Gap(8),
                            Text(
                              services,
                              style: TextStyles.captionMedium(size: 13),
                            ),
                          ],
                          if (b.customerNote != null &&
                              b.customerNote!.trim().isNotEmpty) ...[
                            const Gap(6),
                            Text(
                              b.customerNote!.trim(),
                              style: TextStyles.captionMedium(size: 12),
                            ),
                          ],
                          const Gap(10),
                          Text(
                            _statusLabel(context, b.workflowStatus),
                            style: TextStyles.subtitleMedium(),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
