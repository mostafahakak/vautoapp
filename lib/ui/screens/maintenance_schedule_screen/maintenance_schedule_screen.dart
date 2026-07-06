import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/loading.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/utils/locale_text.dart';
import 'package:volvo/ui/widgets/maintenance_type_dropdown.dart';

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
    final types = useSelector<List<MaintenanceScheduleTypeData>>(
        (s) => s.volvoData.maintenanceScheduleTypes);
    final userCars = useSelector<List<UserCarData>>((s) => s.volvoData.userCars);
    final carModels =
        useSelector<List<CarModelData>>((s) => s.volvoData.carModels);

    final selectedUserCarId = useState<int?>(null);
    final selectedTypeId = useState<int?>(null);
    final loading = useState(false);

    CarModelData? carModelFor(int modelId) {
      for (final m in carModels) {
        if (m.id == modelId) return m;
      }
      return null;
    }

    String carModelLabel(int modelId) =>
        carModelFor(modelId)?.carModel ?? '#$modelId';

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
        backgroundColor: backGroundColor,
        appBar: CustomAppBar(
            title: translate(context, 'app_title_maintenance_schedule')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              translate(context, 'maint_needs_verification'),
              textAlign: TextAlign.center,
              style: TextStyles.bodyMedium(color: greyDarkColor, size: 14),
            ),
          ),
        ),
      );
    }

    final verifiedCars = userCars.where((c) => c.isVerified).toList();
    final bothSelected =
        selectedUserCarId.value != null && selectedTypeId.value != null;

    return Scaffold(
      backgroundColor: backGroundColor,
      appBar: CustomAppBar(
          title: translate(context, 'app_title_maintenance_schedule')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (bypassVerificationTest && !verified)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: warningLightColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                translate(context, 'test_verification_bypass_banner'),
                style: TextStyles.captionMedium(size: 12, color: primaryTextColor),
              ),
            ),

          // Step 1 — select vehicle
          _StepHeader(
            number: '1',
            title: translate(context, 'maint_step_select_car'),
          ),
          const Gap(12),
          if (verifiedCars.isEmpty)
            _InfoCard(
              icon: Icons.directions_car_outlined,
              text: translate(context, 'maint_no_verified_cars'),
            )
          else
            ...verifiedCars.map((c) {
              final selected = selectedUserCarId.value == c.id;
              final model = carModelFor(c.carModel);
              final subtitleParts = <String>[
                if (c.modelYear > 0) '${c.modelYear}',
                if (c.plateNumber.trim().isNotEmpty)
                  '${translate(context, 'maint_plate')}: ${c.plateNumber.trim()}',
              ];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SelectableCard(
                  selected: selected,
                  onTap: () {
                    selectedUserCarId.value = c.id;
                    selectedTypeId.value = null;
                  },
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected ? primaryColor : greyDarkColor,
                        size: 22,
                      ),
                      const Gap(12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              model?.carModel ?? carModelLabel(c.carModel),
                              style: TextStyles.subtitleMedium(
                                color: primaryTextColor,
                                size: 15,
                              ),
                            ),
                            if (subtitleParts.isNotEmpty) ...[
                              const Gap(2),
                              Text(
                                subtitleParts.join('  ·  '),
                                style: TextStyles.captionRegular(
                                  color: greyDarkColor,
                                  size: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

          // Step 2 — select maintenance type
          if (selectedUserCarId.value != null) ...[
            const Gap(24),
            _StepHeader(
              number: '2',
              title: translate(context, 'maint_step_select_type'),
            ),
            const Gap(12),
            if (types.isEmpty)
              _InfoCard(
                icon: Icons.build_outlined,
                text: translate(context, 'maint_no_types'),
              )
            else
              MaintenanceTypeDropdown(
                types: types,
                selectedTypeId: selectedTypeId.value,
                onSelected: (id) => selectedTypeId.value = id,
              ),
          ],

          // Step 3 — results
          if (bothSelected) ...[
            const Gap(24),
            _StepHeader(
              number: '3',
              title: translate(context, 'maint_schedule_heading'),
            ),
            const Gap(12),
            if (loading.value)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: LoadingWidget()),
              )
            else if (schedules.isEmpty)
              _InfoCard(
                icon: Icons.search_off_outlined,
                text: translate(context, 'maint_no_match'),
              )
            else
              ...schedules.map(
                (sched) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ScheduleCard(sched: sched),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final String number;
  final String title;

  const _StepHeader({required this.number, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            number,
            style: TextStyles.bodyMedium(color: whiteColor, size: 13),
          ),
        ),
        const Gap(10),
        Expanded(
          child: Text(
            title,
            style: TextStyles.h1Bold(color: primaryTextColor, size: 16),
          ),
        ),
      ],
    );
  }
}

class _SelectableCard extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  const _SelectableCard({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? primaryColor.withOpacity(0.06) : whiteColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? primaryColor : greyLightColor,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: greyLightColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: greyDarkColor, size: 22),
          const Gap(12),
          Expanded(
            child: Text(
              text,
              style: TextStyles.bodyMedium(color: greyDarkColor, size: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final MaintenanceScheduleData sched;

  const _ScheduleCard({required this.sched});

  @override
  Widget build(BuildContext context) {
    final hasPrice =
        sched.approximatePrice != null && sched.approximatePrice! > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: whiteColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: shadow1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasPrice)
            Row(
              children: [
                Icon(Icons.payments_outlined, color: greyDarkColor, size: 18),
                const Gap(8),
                Text(
                  '${translate(context, 'maint_approx_price')}: ',
                  style: TextStyles.bodyRegular(color: greyDarkColor, size: 13),
                ),
                Text(
                  '${sched.approximatePrice} ${translate(context, 'maint_egp')}',
                  style: TextStyles.subtitleMedium(
                    color: primaryTextColor,
                    size: 14,
                  ),
                ),
              ],
            ),
          if (sched.serviceItemsDetail.isNotEmpty) ...[
            const Gap(14),
            const Divider(height: 1, color: greyLightColor),
            const Gap(12),
            Text(
              translate(context, 'maint_items_included'),
              style: TextStyles.subtitleMedium(
                color: primaryTextColor,
                size: 14,
              ),
            ),
            const Gap(10),
            ...sched.serviceItemsDetail.map((item) {
              final priceBit = item.price != null && item.price! > 0
                  ? ' — ${item.price} ${translate(context, 'maint_egp')}'
                  : '';
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const Gap(10),
                    Expanded(
                      child: Text(
                        '${localizedEnAr(context, item.name, item.nameAr)}$priceBit',
                        style: TextStyles.bodyMedium(
                          color: primaryTextColor,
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
      ),
    );
  }
}
