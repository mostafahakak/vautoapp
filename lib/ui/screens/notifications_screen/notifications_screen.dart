import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/notification_models.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';

class NotificationsScreen extends HookWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final items = useSelector<List<UserNotificationData>>(
        (s) => s.volvoData.notifications);

    useEffect(() {
      dispatch(FetchNotificationsAction());
      return null;
    }, const []);

    return Scaffold(
      appBar: CustomAppBar(title: translate(context, 'app_title_notifications')),
      body: RefreshIndicator(
        onRefresh: () async {
          await dispatch(FetchNotificationsAction());
        },
        child: items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: TextUtils(
                        text: translate(context, 'notifications_empty'),
                        style: TextStyles.bodyMedium(color: secondryColor),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Gap(8),
                itemBuilder: (context, i) {
                  final n = items[i];
                  return Material(
                    color: n.isRead ? whiteColor : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        if (!n.isRead) {
                          dispatch(MarkNotificationReadAction(n.id));
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextUtils(
                                    text: n.title.isEmpty
                                        ? translate(
                                            context, 'notifications_no_title')
                                        : n.title,
                                    style: TextStyles.subtitleMedium(
                                        size: 15,
                                        color: n.isRead
                                            ? secondryColor
                                            : Colors.black87),
                                  ),
                                ),
                                if (n.bookingId != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: primaryColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: TextUtils(
                                      text: translate(
                                              context, 'notifications_booking')
                                          .replaceAll('{id}', '${n.bookingId}'),
                                      style: TextStyles.caption(
                                          size: 11, color: primaryColor),
                                    ),
                                  ),
                              ],
                            ),
                            if (n.body.isNotEmpty) ...[
                              const Gap(6),
                              TextUtils(
                                text: n.body,
                                style: TextStyles.bodyMedium(
                                    size: 14, color: secondryColor),
                              ),
                            ],
                            if (n.createdAt != null &&
                                n.createdAt!.isNotEmpty) ...[
                              const Gap(8),
                              TextUtils(
                                text: n.kind,
                                style: TextStyles.caption(
                                    size: 11, color: Colors.black38),
                              ),
                              TextUtils(
                                text: n.createdAt!,
                                style: TextStyles.caption(
                                    size: 11, color: Colors.black38),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
