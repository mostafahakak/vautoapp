import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/loading.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/utils/locale_text.dart';

class MaintenanceScheduleScreen extends HookWidget {
  /// TEST ONLY: long-press home tile to open without verification — remove later.
  final bool bypassVerificationTest;

  const MaintenanceScheduleScreen({
    super.key,
    this.bypassVerificationTest = false,
  });

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final verified = useIsAccountVerified();
    final schedules = useSelector<List<MaintenanceScheduleData>>(
        (state) => state.volvoData.maintenanceSchedules);
    final types =
        useSelector<List<MaintenanceScheduleTypeData>>((s) => s.volvoData.maintenanceScheduleTypes);
    final userCars = useSelector<List<UserCarData>>((s) => s.volvoData.userCars);
    final carModels = useSelector<List<CarModelData>>((s) => s.volvoData.carModels);

    final selectedUserCarId = useState<int?>(null);
    final selectedTypeId = useState<int?>(null);
    final loading = useState(false);

    String carModelLabel(int modelId) {
      try {
        return carModels.firstWhere((m) => m.id == modelId).carModel;
      } catch (_) {
        return '#$modelId';
      }
    }

    useEffect(() {
      unawaited(Future(() async {
        dispatch(FetchMaintenanceScheduleTypesAction());
        dispatch(FetchUserCarsAction());
        dispatch(FetchCarModelsAction());
      }));
      return null;
    }, const []);

    Future<void> refetchSchedule() async {
      final uid = selectedUserCarId.value;
      final tid = selectedTypeId.value;
      if (uid == null || tid == null) return;
      UserCarData? uc;
      for (final c in userCars) {
        if (c.id == uid) {
          uc = c;
          break;
        }
      }
      if (uc == null || !uc.isVerified) return;
      loading.value = true;
      try {
        await dispatch(FetchMaintenanceScheduleAction(
          carModelId: uc.carModel,
          maintenanceTypeId: tid,
        ));
      } finally {
        loading.value = false;
      }
    }

    useEffect(() {
      final uid = selectedUserCarId.value;
      final tid = selectedTypeId.value;
      if (uid == null || tid == null) {
        dispatch(ClearMaintenanceSchedulesAction());
        return null;
      }
      unawaited(refetchSchedule());
      return null;
    }, [selectedUserCarId.value, selectedTypeId.value]);

    if (!verified && !bypassVerificationTest) {
      return Scaffold(
        appBar: CustomAppBar(
            title: translate(context, 'app_title_maintenance_schedule')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: TextUtils(
              textAlign: TextAlign.center,
              truncate: false,
              text: translate(context, 'maint_needs_verification'),
              style: TextStyles.bodyMedium(),
            ),
          ),
        ),
      );
    }

    final verifiedCars = userCars.where((c) => c.isVerified).toList();

    MaintenanceScheduleData? current;
    if (selectedUserCarId.value != null && selectedTypeId.value != null) {
      current = schedules.isNotEmpty ? schedules.first : null;
    }

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_maintenance_schedule')),
      body: Column(
        children: [
          if (bypassVerificationTest && !verified)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: warningLightColor,
              child: TextUtils(
                truncate: false,
                text: translate(context, 'test_verification_bypass_banner'),
                style: TextStyles.captionMedium(size: 12),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Image.asset(
              Assets.newlogowhiteblue.path,
              height: 80,
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: secondryColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  TextUtils(
                    text: translate(context, 'maint_step_select_car'),
                    style: TextStyles.h1Bold(size: 16, color: whiteColor),
                  ),
                  const Gap(10),
                  if (verifiedCars.isEmpty)
                    TextUtils(
                      truncate: false,
                      text: translate(context, 'maint_no_verified_cars'),
                      style: TextStyles.bodyMedium(color: whiteColor, size: 14),
                    )
                  else
                    ...verifiedCars.map((c) {
                      final selected = selectedUserCarId.value == c.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: selected
                              ? whiteColor.withValues(alpha: 0.2)
                              : whiteColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: () {
                              selectedUserCarId.value = c.id;
                              selectedTypeId.value = null;
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Icon(
                                    selected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_off,
                                    color: whiteColor,
                                    size: 22,
                                  ),
                                  const Gap(12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        TextUtils(
                                          text: carModelLabel(c.carModel),
                                          style: TextStyles.subtitleMedium(
                                            color: whiteColor,
                                            size: 15,
                                          ),
                                        ),
                                        TextUtils(
                                          text:
                                              '${translate(context, 'maint_plate')}: ${c.plateNumber}',
                                          style: TextStyles.caption(
                                            color: whiteColor.withValues(
                                                alpha: 0.85),
                                            size: 12,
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
                    }),
                  if (selectedUserCarId.value != null) ...[
                    const Gap(22),
                    TextUtils(
                      text: translate(context, 'maint_step_select_type'),
                      style: TextStyles.h1Bold(size: 16, color: whiteColor),
                    ),
                    const Gap(10),
                    if (types.isEmpty)
                      TextUtils(
                        truncate: false,
                        text: translate(context, 'maint_no_types'),
                        style: TextStyles.bodyMedium(color: whiteColor, size: 14),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: types.map((t) {
                          final sel = selectedTypeId.value == t.id;
                          return ChoiceChip(
                            label: Text(
                              localizedEnAr(context, t.name, t.nameAr),
                            ),
                            selected: sel,
                            onSelected: (_) {
                              selectedTypeId.value = t.id;
                            },
                            selectedColor: primaryLightColor,
                            labelStyle: TextStyle(
                              color: sel ? primaryColor : whiteColor,
                              fontWeight: FontWeight.w600,
                            ),
                            backgroundColor:
                                whiteColor.withValues(alpha: 0.12),
                            side: BorderSide(
                              color: sel ? primaryLightColor : greyLightColor,
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                  if (loading.value &&
                      selectedUserCarId.value != null &&
                      selectedTypeId.value != null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: LoadingWidget()),
                    ),
                  if (!loading.value &&
                      selectedUserCarId.value != null &&
                      selectedTypeId.value != null) ...[
                    const Gap(24),
                    if (current == null)
                      TextUtils(
                        truncate: false,
                        text: translate(context, 'maint_no_match'),
                        style: TextStyles.bodyMedium(color: whiteColor, size: 14),
                      )
                    else ...[
                      Builder(
                        builder: (context) {
                          final sched = current!;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextUtils(
                                text: translate(context, 'maint_schedule_heading'),
                                style: TextStyles.h1Bold(size: 15, color: whiteColor),
                              ),
                              Builder(
                                builder: (context) {
                                  final typeLine = localizedEnAr(
                                    context,
                                    sched.maintenanceTypeName?.trim() ?? '',
                                    sched.maintenanceTypeNameAr,
                                  );
                                  if (typeLine.isEmpty) return const SizedBox.shrink();
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Gap(6),
                                      TextUtils(
                                        text: typeLine,
                                        style: TextStyles.bodyMedium(
                                          color: primaryLightColor,
                                          size: 14,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              if (sched.approximatePrice != null &&
                                  sched.approximatePrice! > 0) ...[
                                const Gap(10),
                                TextUtils(
                                  text:
                                      '${translate(context, 'maint_approx_price')}: ${sched.approximatePrice} ${translate(context, 'maint_egp')}',
                                  style: TextStyles.subtitleMedium(
                                    color: whiteColor,
                                    size: 14,
                                  ),
                                ),
                              ],
                              if (sched.serviceItemsDetail.isNotEmpty) ...[
                                const Gap(14),
                                TextUtils(
                                  text: translate(context, 'maint_items_included'),
                                  style: TextStyles.subtitleMedium(
                                    color: whiteColor,
                                    size: 14,
                                  ),
                                ),
                                const Gap(8),
                                ...sched.serviceItemsDetail.map((item) {
                                  final priceBit = item.price != null && item.price! > 0
                                      ? ' — ${item.price} ${translate(context, 'maint_egp')}'
                                      : '';
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        TextUtils(
                                          text: '• ',
                                          style: TextStyles.bodyMedium(
                                            color: primaryLightColor,
                                            size: 14,
                                          ),
                                        ),
                                        Expanded(
                                          child: TextUtils(
                                            truncate: false,
                                            text:
                                                '${localizedEnAr(context, item.name, item.nameAr)}$priceBit',
                                            style: TextStyles.bodyMedium(
                                              color: whiteColor,
                                              size: 13,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
