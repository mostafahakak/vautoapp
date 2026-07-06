import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:async_redux/async_redux.dart';
import 'package:volvo/business/auth/auth_selectors.dart';
import 'package:volvo/business/base/hooks.dart';
import 'package:volvo/business/volvo_data/volvo_data_actions.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/buttons/loading_button.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/loading.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/config/text_utils.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/custom_app_bar/custom_app_bar.dart';
import 'package:volvo/ui/screens/profile_screen/my_cars_screen/my_car_screen.dart';
import 'package:volvo/ui/screens/profile_screen/my_service_bookings_screen.dart';
import 'package:volvo/ui/utils/locale_text.dart';
import 'package:volvo/ui/widgets/maintenance_type_dropdown.dart';

bool _timingRowHasAvailability(TimingData t) {
  if (t.slots.isNotEmpty) {
    return t.slots.any((s) => s.available);
  }
  return t.available;
}

int _firstBookableSlotIndex(TimingData t) {
  final fromSlots = t.slots.where((s) => s.available).map((s) => s.slotIndex);
  if (fromSlots.isNotEmpty) return fromSlots.first;
  if (t.slots.isEmpty && t.available) return 0;
  return 0;
}

bool isRegularMaintenanceCategory(ServiceCategoryData? category) {
  if (category == null) return false;
  final name = category.name.trim().toLowerCase();
  final nameAr = category.nameAr.trim();
  if (name.contains('regular maintenance')) return true;
  if (nameAr.contains('صيانة دورية') || category.name.contains('صيانة دورية')) {
    return true;
  }
  return false;
}

ServiceData? serviceForMaintenanceSchedule(
  MaintenanceScheduleData schedule,
  List<ServiceData> services,
) {
  for (final s in services) {
    if (s.sourceMaintenanceId == schedule.id) return s;
  }
  final typeName = (schedule.maintenanceTypeName ?? '').trim().toLowerCase();
  if (typeName.isNotEmpty) {
    for (final s in services) {
      if (s.name.trim().toLowerCase() == typeName) return s;
    }
  }
  return null;
}

class BookServiceScreen extends HookWidget {
  /// TEST ONLY: long-press home tile — remove later.
  final bool bypassVerificationTest;

  const BookServiceScreen({
    super.key,
    this.bypassVerificationTest = false,
  });

  static List<ServiceData> _servicesForFilters(
    List<ServiceData> all, {
    int? branchId,
    int? categoryId,
    int? carModelId,
  }) {
    return all.where((s) {
      if (s.onlyAtBranchId != null && branchId != null && s.onlyAtBranchId != branchId) {
        return false;
      }
      if (categoryId != null && s.categoryId != categoryId) return false;
      if (carModelId != null && s.compatibleWith.isNotEmpty) {
        final ok = s.compatibleWith.any((m) => m.id == carModelId);
        if (!ok) return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final dispatch = useDispatch();
    final verified = useIsAccountVerified();
    final bookingBranches = useSelector<List<BranchData>>((s) => s.volvoData.bookingBranches);
    final categories = useSelector<List<ServiceCategoryData>>((s) => s.volvoData.serviceCategories);
    final services = useSelector<List<ServiceData>>((s) => s.volvoData.services);
    final userCars = useSelector<List<UserCarData>>((s) => s.volvoData.userCars);
    final verifiedUserCars =
        userCars.where((c) => c.isVerified).toList(growable: false);
    final carModels = useSelector<List<CarModelData>>((s) => s.volvoData.carModels);
    final times = useSelector<List<TimingData>>((s) => s.volvoData.availableTimes);
    final maintenanceTypes =
        useSelector<List<MaintenanceScheduleTypeData>>(
            (s) => s.volvoData.maintenanceScheduleTypes);
    final maintenanceSchedules =
        useSelector<List<MaintenanceScheduleData>>(
            (s) => s.volvoData.maintenanceSchedules);

    final selectedServiceIds = useState<Set<int>>({});
    final userCarId = useState<int?>(null);
    final selectedMaintTypeId = useState<int?>(null);
    final maintScheduleLoading = useState(false);
    /// Service category filter (`null` only while categories are not loaded yet).
    final categoryId = useState<int?>(null);
    final branchId = useState<int?>(null);
    final date = useState<DateTime?>(null);
    final timeId = useState<int?>(null);
    final slotIndex = useState<int?>(null);
    final booking = useState(false);
    final noteController = useTextEditingController();

    useEffect(() {
      dispatch(FetchUserCarsAction());
      dispatch(FetchBookingBranchesAction());
      dispatch(FetchServiceCategoriesAction());
      dispatch(FetchMaintenanceScheduleTypesAction());
      return null;
    }, const []);

    useEffect(() {
      final sel = userCarId.value;
      if (sel != null && !verifiedUserCars.any((c) => c.id == sel)) {
        userCarId.value = null;
      }
      return null;
    }, [verifiedUserCars.length, userCars.length]);

    useEffect(() {
      int? carModel;
      for (final c in verifiedUserCars) {
        if (c.id == userCarId.value) {
          carModel = c.carModel;
          break;
        }
      }
      dispatch(FetchServicesAction(carModelId: carModel));
      return null;
    }, [userCarId.value, verifiedUserCars.length]);

    int? selectedCarModelId;
    for (final c in verifiedUserCars) {
      if (c.id == userCarId.value) {
        selectedCarModelId = c.carModel;
        break;
      }
    }

    useEffect(() {
      if (categories.isEmpty) return null;
      final cur = categoryId.value;
      final ids = categories.map((c) => c.id).toSet();
      if (cur == null || !ids.contains(cur)) {
        categoryId.value = categories.first.id;
      }
      return null;
    }, [categories]);

    ServiceCategoryData? selectedCategory;
    for (final c in categories) {
      if (c.id == categoryId.value) {
        selectedCategory = c;
        break;
      }
    }
    final regularMaintenance = isRegularMaintenanceCategory(selectedCategory);

    final bookingServices = _servicesForFilters(
      services,
      branchId: branchId.value,
      categoryId: categoryId.value,
      carModelId: selectedCarModelId,
    );

    useEffect(() {
      if (regularMaintenance && selectedMaintTypeId.value != null) return null;
      final bid = branchId.value;
      if (services.isEmpty) return null;
      final allowed = _servicesForFilters(
        services,
        branchId: bid,
        categoryId: categoryId.value,
        carModelId: selectedCarModelId,
      ).map((e) => e.id).toSet();
      selectedServiceIds.value =
          Set<int>.from(selectedServiceIds.value.where(allowed.contains));
      return null;
    }, [branchId.value, categoryId.value, selectedCarModelId, services, regularMaintenance, selectedMaintTypeId.value]);

    useEffect(() {
      if (!regularMaintenance) {
        selectedMaintTypeId.value = null;
        dispatch(ClearMaintenanceSchedulesAction());
        return null;
      }
      selectedMaintTypeId.value = null;
      selectedServiceIds.value = {};
      dispatch(ClearMaintenanceSchedulesAction());
      return null;
    }, [categoryId.value, regularMaintenance]);

    useEffect(() {
      userCarId.value;
      if (regularMaintenance) {
        selectedMaintTypeId.value = null;
        selectedServiceIds.value = {};
        dispatch(ClearMaintenanceSchedulesAction());
      }
      return null;
    }, [userCarId.value, regularMaintenance]);

    useEffect(() {
      final tid = selectedMaintTypeId.value;
      final carModel = selectedCarModelId;
      if (!regularMaintenance || tid == null || carModel == null) {
        return null;
      }
      var cancelled = false;
      maintScheduleLoading.value = true;
      unawaited(Future(() async {
        try {
          await dispatch(FetchMaintenanceScheduleAction(
            carModelId: carModel,
            maintenanceTypeId: tid,
          ));
        } finally {
          if (!cancelled) maintScheduleLoading.value = false;
        }
      }));
      return () {
        cancelled = true;
      };
    }, [regularMaintenance, selectedMaintTypeId.value, selectedCarModelId]);

    useEffect(() {
      if (!regularMaintenance || maintenanceSchedules.isEmpty) return null;
      final ids = <int>{};
      for (final sched in maintenanceSchedules) {
        final svc = serviceForMaintenanceSchedule(sched, bookingServices);
        if (svc != null) ids.add(svc.id);
      }
      if (ids.isNotEmpty) {
        selectedServiceIds.value = ids;
      }
      return null;
    }, [
      regularMaintenance,
      maintenanceSchedules.length,
      bookingServices.length,
      selectedMaintTypeId.value,
    ]);

    final timesLoading = useState(false);

    useEffect(() {
      final bid = branchId.value;
      final d = date.value;
      if (bid == null || d == null) {
        timesLoading.value = false;
        return null;
      }
      timesLoading.value = true;
      var cancelled = false;
      () async {
        try {
          await dispatch(FetchAvailableTimesAction(
            branchId: bid,
            date: DateFormat('yyyy-MM-dd').format(d),
          ));
        } finally {
          if (!cancelled) timesLoading.value = false;
        }
      }();
      return () {
        cancelled = true;
      };
    }, [branchId.value, date.value]);

    if (!verified && !bypassVerificationTest) {
      return Scaffold(
        appBar: CustomAppBar(
            title: translate(context, 'app_title_book_service')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: TextUtils(
              textAlign: TextAlign.center,
              truncate: false,
              text: translate(context, 'book_needs_verification'),
              style: TextStyles.bodyMedium(),
            ),
          ),
        ),
      );
    }

    Future<void> submit() async {
      final bid = branchId.value;
      final cid = userCarId.value;
      final d = date.value;
      final tid = timeId.value;
      final sid = slotIndex.value;
      if (bid == null ||
          cid == null ||
          d == null ||
          tid == null ||
          sid == null ||
          selectedServiceIds.value.isEmpty ||
          (regularMaintenance && selectedMaintTypeId.value == null)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(translate(context, 'book_complete_fields'))),
        );
        return;
      }

      final itemSelections = <Map<String, dynamic>>[];
      for (final serviceId in selectedServiceIds.value) {
        ServiceData? svc;
        for (final s in bookingServices) {
          if (s.id == serviceId) {
            svc = s;
            break;
          }
        }
        if (svc == null) continue;
        var itemIds = svc.items.map((e) => e.id).toList();
        if (itemIds.isEmpty && regularMaintenance) {
          for (final sched in maintenanceSchedules) {
            final matched = serviceForMaintenanceSchedule(sched, bookingServices);
            if (matched?.id == serviceId) {
              itemIds = sched.serviceItemsDetail.map((e) => e.id).toList();
              break;
            }
          }
        }
        if (itemIds.isEmpty) continue;
        itemIds.sort();
        itemSelections.add({
          'service_id': serviceId,
          'item_ids': itemIds,
        });
      }

      final note = noteController.text.trim();
      booking.value = true;
      try {
        await dispatch(BookServiceAction(
          services: selectedServiceIds.value.toList(),
          timeId: tid,
          userCar: cid,
          branchId: bid,
          date: DateFormat('yyyy-MM-dd').format(d),
          slotIndex: sid,
          customerNote: note.isEmpty ? null : note,
          serviceItemSelections: itemSelections,
        ));
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(translate(context, 'book_success_whatsapp'))),
        );
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const MyServiceBookingsScreen(),
          ),
        );
      } on UserException catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      } finally {
        booking.value = false;
      }
    }

    if (userCars.isEmpty) {
      return Scaffold(
        appBar: CustomAppBar(
            title: translate(context, 'app_title_book_service')),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextUtils(
                  textAlign: TextAlign.center,
                  truncate: false,
                  text: translate(context, 'book_add_vehicle_first'),
                  style: TextStyles.bodyMedium(),
                ),
                const Gap(20),
                FilledButton(
                  onPressed: () => UI.push(context, const MyCarsScreen()),
                  child: Text(translate(context, 'book_go_my_cars')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (verifiedUserCars.isEmpty) {
      return Scaffold(
        appBar: CustomAppBar(
            title: translate(context, 'app_title_book_service')),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextUtils(
                  textAlign: TextAlign.center,
                  truncate: false,
                  text: translate(context, 'book_all_cars_pending_verification'),
                  style: TextStyles.bodyMedium(),
                ),
                const Gap(20),
                FilledButton(
                  onPressed: () => UI.push(context, const MyCarsScreen()),
                  child: Text(translate(context, 'book_go_my_cars')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
          title: translate(context, 'app_title_book_service')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (bypassVerificationTest && !verified)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: warningLightColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextUtils(
                      truncate: false,
                      text: translate(
                          context, 'test_verification_bypass_banner'),
                      style: TextStyles.captionMedium(size: 12),
                    ),
                  ),
                ),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  Assets.service1.path,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const Gap(20),
              TextUtils(
                  text: translate(context, 'book_your_car'),
                  style: TextStyles.h1Bold(size: 16)),
              const Gap(4),
              TextUtils(
                text: translate(context, 'book_your_car_subtitle'),
                style: TextStyles.caption(size: 12, color: secondryColor),
                truncate: false,
              ),
              const Gap(10),
              Builder(
                builder: (context) {
                  UserCarData? selCar;
                  for (final c in verifiedUserCars) {
                    if (c.id == userCarId.value) {
                      selCar = c;
                      break;
                    }
                  }
                  String? modelName;
                  if (selCar != null) {
                    for (final m in carModels) {
                      if (m.id == selCar.carModel) {
                        modelName = m.carModel;
                        break;
                      }
                    }
                  }
                  final carTitle = selCar == null
                      ? translate(context, 'book_choose_vehicle')
                      : (modelName ?? translate(context, 'book_car_fallback'));
                  final carSubtitle = selCar == null
                      ? translate(context, 'book_dropdown_tap_hint')
                      : (selCar.plateNumber.trim().isNotEmpty
                          ? '${translate(context, 'book_plate_label')}: ${selCar.plateNumber}'
                          : null);
                  return _BookServiceDropdownTrigger(
                    icon: Icons.directions_car_rounded,
                    title: carTitle,
                    subtitle: carSubtitle,
                    isPlaceholder: selCar == null,
                    onTap: () async {
                      await showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        builder: (sheetCtx) {
                          final maxH =
                              MediaQuery.of(sheetCtx).size.height * 0.55;
                          return SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 4,
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: greyLightColor,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          translate(
                                              sheetCtx, 'book_your_car'),
                                          style: TextStyles.h1Bold(size: 17),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.close),
                                        onPressed: () =>
                                            Navigator.pop(sheetCtx),
                                      ),
                                    ],
                                  ),
                                  const Gap(8),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxHeight: maxH),
                                    child: ListView(
                                      shrinkWrap: true,
                                      children: [
                                        ...verifiedUserCars.map((c) {
                                          String? name;
                                          for (final m in carModels) {
                                            if (m.id == c.carModel) {
                                              name = m.carModel;
                                              break;
                                            }
                                          }
                                          final t = name ??
                                              translate(
                                                  sheetCtx, 'book_car_fallback');
                                          final sel = userCarId.value == c.id;
                                          final sub = c.plateNumber
                                                  .trim()
                                                  .isEmpty
                                              ? null
                                              : '${translate(sheetCtx, 'book_plate_label')}: ${c.plateNumber}';
                                          return _BookServiceSelectCard(
                                            selected: sel,
                                            icon: Icons.directions_car_rounded,
                                            title: t,
                                            subtitle: sub,
                                            onTap: () {
                                              userCarId.value = c.id;
                                              Navigator.pop(sheetCtx);
                                            },
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
              const Gap(20),
              TextUtils(
                  text: translate(context, 'book_branch'),
                  style: TextStyles.h1Bold(size: 16)),
              const Gap(4),
              TextUtils(
                text: translate(context, 'book_branch_subtitle'),
                style: TextStyles.caption(size: 12, color: secondryColor),
                truncate: false,
              ),
              const Gap(10),
              if (bookingBranches.isEmpty)
                const Center(child: LoadingWidget())
              else
                Builder(
                  builder: (context) {
                    BranchData? selBranch;
                    for (final b in bookingBranches) {
                      if (b.id == branchId.value) {
                        selBranch = b;
                        break;
                      }
                    }
                    final branchTitle = selBranch == null
                        ? translate(context, 'book_choose_branch_dropdown')
                        : _displayBranchName(selBranch.name);
                    final branchSubtitle = selBranch == null
                        ? translate(context, 'book_dropdown_tap_hint')
                        : _bookBranchSubtitle(context, selBranch);
                    return _BookServiceDropdownTrigger(
                      icon: Icons.location_on_rounded,
                      title: branchTitle,
                      subtitle: branchSubtitle,
                      isPlaceholder: selBranch == null,
                      onTap: () async {
                        await showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: (sheetCtx) {
                            final maxH =
                                MediaQuery.of(sheetCtx).size.height * 0.55;
                            return SafeArea(
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 16),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 4,
                                      margin: const EdgeInsets.only(bottom: 12),
                                      decoration: BoxDecoration(
                                        color: greyLightColor,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            translate(sheetCtx, 'book_branch'),
                                            style: TextStyles.h1Bold(size: 17),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.close),
                                          onPressed: () =>
                                              Navigator.pop(sheetCtx),
                                        ),
                                      ],
                                    ),
                                    const Gap(8),
                                    ConstrainedBox(
                                      constraints:
                                          BoxConstraints(maxHeight: maxH),
                                      child: ListView(
                                        shrinkWrap: true,
                                        children: [
                                          ...bookingBranches.map((b) {
                                            final sel =
                                                branchId.value == b.id;
                                            final sub =
                                                _bookBranchSubtitle(sheetCtx, b);
                                            return _BookServiceSelectCard(
                                              selected: sel,
                                              icon: Icons.location_on_rounded,
                                              title: _displayBranchName(b.name),
                                              subtitle: sub,
                                              onTap: () {
                                                branchId.value = b.id;
                                                timeId.value = null;
                                                slotIndex.value = null;
                                                Navigator.pop(sheetCtx);
                                              },
                                            );
                                          }),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              const Gap(16),
              TextUtils(
                  text: translate(context, 'book_category'),
                  style: TextStyles.h1Bold(size: 16)),
              const Gap(8),
              if (categories.isEmpty)
                TextUtils(
                  text: translate(context, 'book_categories_loading'),
                  style: TextStyles.captionMedium(),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories
                      .map(
                        (c) => ChoiceChip(
                          label: Text(localizedEnAr(context, c.name, c.nameAr)),
                          selected: categoryId.value == c.id,
                          onSelected: (_) {
                            categoryId.value = c.id;
                            selectedMaintTypeId.value = null;
                            selectedServiceIds.value = {};
                          },
                        ),
                      )
                      .toList(),
                ),
              const Gap(16),
              if (regularMaintenance) ...[
                TextUtils(
                  text: translate(context, 'maint_step_select_type'),
                  style: TextStyles.h1Bold(size: 16),
                ),
                const Gap(8),
                if (userCarId.value == null)
                  TextUtils(
                    text: translate(context, 'book_choose_vehicle'),
                    style: TextStyles.captionMedium(),
                  )
                else if (maintenanceTypes.isEmpty)
                  TextUtils(
                    text: translate(context, 'maint_no_types'),
                    style: TextStyles.captionMedium(),
                  )
                else
                  MaintenanceTypeDropdown(
                    types: maintenanceTypes,
                    selectedTypeId: selectedMaintTypeId.value,
                    onSelected: (id) => selectedMaintTypeId.value = id,
                  ),
                if (userCarId.value != null &&
                    selectedMaintTypeId.value != null) ...[
                  const Gap(16),
                  TextUtils(
                    text: translate(context, 'maint_schedule_heading'),
                    style: TextStyles.h1Bold(size: 16),
                  ),
                  const Gap(8),
                  if (maintScheduleLoading.value)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: LoadingWidget()),
                    )
                  else if (maintenanceSchedules.isEmpty)
                    TextUtils(
                      text: translate(context, 'maint_no_match'),
                      style: TextStyles.captionMedium(),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: maintenanceSchedules
                          .map(
                            (sched) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _BookMaintScheduleCard(sched: sched),
                            ),
                          )
                          .toList(),
                    ),
                  const Gap(12),
                  Text(
                    translate(context, 'book_request_note'),
                    style: TextStyles.caption(size: 12, color: secondryColor),
                  ),
                  const Gap(4),
                  TextField(
                    controller: noteController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: translate(context, 'book_request_note_hint'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ] else ...[
                TextUtils(
                    text: translate(context, 'book_service_type'),
                    style: TextStyles.h1Bold(size: 16)),
                const Gap(8),
                if (branchId.value == null)
                  TextUtils(
                    text: translate(context, 'book_choose_branch_services'),
                    style: TextStyles.captionMedium(),
                  )
                else if (bookingServices.isEmpty)
                  TextUtils(
                    text: translate(context, 'book_no_services_for_filters'),
                    style: TextStyles.captionMedium(),
                  )
                else ...[
                  Text(
                    translate(context, 'book_service_price_indicative'),
                    style: TextStyles.caption(size: 12, color: secondryColor),
                  ),
                  const Gap(8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: bookingServices.map((s) {
                      final sel = selectedServiceIds.value.contains(s.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: sel ? primaryColor : greyLightColor,
                              width: sel ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: sel,
                                onChanged: (on) {
                                  final next =
                                      Set<int>.from(selectedServiceIds.value);
                                  if (on == true) {
                                    next.add(s.id);
                                  } else {
                                    next.remove(s.id);
                                  }
                                  selectedServiceIds.value = next;
                                },
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextUtils(
                                      text: localizedEnAr(
                                          context, s.name, s.nameAr),
                                      style: TextStyles.subtitleMedium(),
                                    ),
                                    if (s.price > 0) ...[
                                      const Gap(4),
                                      TextUtils(
                                        text:
                                            '${translate(context, 'book_periodic_estimate_prefix')} ${s.price} ${translate(context, 'currency_egp_short')}',
                                        style: TextStyles.caption(
                                          size: 11,
                                          color: secondryColor,
                                        ),
                                      ),
                                    ],
                                    if (sel && s.items.isNotEmpty) ...[
                                      const Gap(8),
                                      Text(
                                        translate(
                                            context, 'book_line_items_heading'),
                                        style: TextStyles.caption(
                                          size: 12,
                                          color: secondryColor,
                                        ),
                                      ),
                                      const Gap(6),
                                      ...s.items.map((it) {
                                        final p = it.price;
                                        final hasPrice = p != null && p > 0;
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 6),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              TextUtils(
                                                text: localizedEnAr(context,
                                                    it.name, it.nameAr),
                                                style: TextStyles.captionMedium(
                                                  size: 12,
                                                ),
                                              ),
                                              if (it.description.isNotEmpty) ...[
                                                const Gap(2),
                                                TextUtils(
                                                  text: it.description,
                                                  style: TextStyles.caption(
                                                    size: 10,
                                                    color: secondryColor,
                                                  ),
                                                ),
                                              ],
                                              const Gap(4),
                                              Text.rich(
                                                TextSpan(
                                                  style: TextStyles.caption(
                                                    size: 10,
                                                    color: secondryColor,
                                                  ),
                                                  children: [
                                                    TextSpan(
                                                      text: hasPrice
                                                          ? '$p ${translate(context, 'currency_egp_short')}'
                                                          : '—',
                                                    ),
                                                    TextSpan(
                                                      text:
                                                          ' · ${translate(context, 'book_item_price_final_note')}',
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const Gap(12),
                  Text(
                    translate(context, 'book_request_note'),
                    style: TextStyles.caption(size: 12, color: secondryColor),
                  ),
                  const Gap(4),
                  TextField(
                    controller: noteController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: translate(context, 'book_request_note_hint'),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ],
              const Gap(16),
              TextUtils(
                  text: translate(context, 'book_date'),
                  style: TextStyles.h1Bold(size: 16)),
              const Gap(8),
              TextUtils(
                text: translate(context, 'book_fridays_closed'),
                style: TextStyles.captionMedium(size: 12),
              ),
              const Gap(6),
              OutlinedButton(
                onPressed: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 365)),
                    initialDate: date.value ?? now,
                    selectableDayPredicate: (d) => d.weekday != DateTime.friday,
                  );
                  if (picked != null) {
                    date.value = picked;
                    timeId.value = null;
                    slotIndex.value = null;
                  }
                },
                child: Text(
                  date.value == null
                      ? translate(context, 'book_choose_date')
                      : DateFormat.yMMMd(
                              Localizations.localeOf(context).toString())
                          .format(date.value!),
                ),
              ),
              const Gap(16),
              TextUtils(
                  text: translate(context, 'book_time_choose'),
                  style: TextStyles.h1Bold(size: 16)),
              const Gap(8),
              if (branchId.value == null || date.value == null)
                TextUtils(
                  text: translate(context, 'book_pick_branch_date'),
                  style: TextStyles.captionMedium(),
                )
              else if (timesLoading.value)
                const Center(child: LoadingWidget())
              else if (times.isEmpty)
                TextUtils(
                  text: translate(context, 'book_no_times_for_day'),
                  style: TextStyles.captionMedium(),
                )
              else if (!times.any(_timingRowHasAvailability))
                TextUtils(
                  text: translate(context, 'book_all_slots_booked'),
                  style: TextStyles.captionMedium(),
                )
              else
                ...times.where(_timingRowHasAvailability).map((t) {
                  final useSlot = _firstBookableSlotIndex(t);
                  final selected = timeId.value == t.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          timeId.value = t.id;
                          slotIndex.value = useSlot;
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? primaryColor : greyLightColor,
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: Text(
                            _formatTime12h(context, t.time),
                            textAlign: TextAlign.center,
                            style: TextStyles.subtitleMedium(),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              const Gap(24),
              LoadingButton(
                busy: booking.value,
                onPressed: submit,
                text: translate(context, 'book_confirm_booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// API may store branch names as snake_case; show readable text in the UI.
String _displayBranchName(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return t;
  if (!t.contains('_')) return t;
  return t
      .replaceAll('_', ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .map((w) => w.length == 1
          ? w.toUpperCase()
          : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
      .join(' ');
}

String? _bookBranchSubtitle(BuildContext context, BranchData b) {
  final addr = b.address.trim();
  if (addr.isNotEmpty) {
    return '${translate(context, 'book_address_label')}: $addr';
  }
  final desc = b.description.trim();
  if (desc.isNotEmpty) {
    final short = desc.length > 100 ? '${desc.substring(0, 97)}…' : desc;
    return '${translate(context, 'book_branch_details_label')}: $short';
  }
  return null;
}

class _BookServiceDropdownTrigger extends StatelessWidget {
  const _BookServiceDropdownTrigger({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.isPlaceholder,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool isPlaceholder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final filled = !isPlaceholder;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: filled ? primaryColor : greyLightColor,
                width: filled ? 2 : 1,
              ),
              color: filled ? primaryColor.withValues(alpha: 0.07) : whiteColor,
              boxShadow: [
                BoxShadow(
                  color: filled
                      ? primaryColor.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.05),
                  blurRadius: filled ? 10 : 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: filled
                        ? primaryColor.withValues(alpha: 0.18)
                        : secondryColor.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: filled ? primaryColor : secondryColor,
                    size: 24,
                  ),
                ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: isPlaceholder
                            ? TextStyles.captionMedium(
                                size: 14,
                                color: secondryColor,
                              )
                            : TextStyles.subtitleMedium(),
                      ),
                      if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                        const Gap(2),
                        Text(
                          subtitle!.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.caption(
                            size: 12,
                            color: secondryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Gap(4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: primaryColor,
                  size: 28,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BookServiceSelectCard extends StatelessWidget {
  const _BookServiceSelectCard({
    required this.selected,
    required this.onTap,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final bool selected;
  final VoidCallback onTap;
  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? primaryColor : greyLightColor,
                width: selected ? 2 : 1,
              ),
              color: selected ? primaryColor.withValues(alpha: 0.07) : whiteColor,
              boxShadow: [
                BoxShadow(
                  color: selected
                      ? primaryColor.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.05),
                  blurRadius: selected ? 10 : 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected
                        ? primaryColor.withValues(alpha: 0.18)
                        : secondryColor.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: selected ? primaryColor : secondryColor,
                    size: 24,
                  ),
                ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyles.subtitleMedium(),
                      ),
                      if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                        const Gap(2),
                        Text(
                          subtitle!.trim(),
                          style: TextStyles.caption(
                            size: 12,
                            color: secondryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Gap(8),
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: selected
                      ? primaryColor
                      : greyDarkColor.withValues(alpha: 0.35),
                  size: selected ? 26 : 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BookMaintScheduleCard extends StatelessWidget {
  final MaintenanceScheduleData sched;

  const _BookMaintScheduleCard({required this.sched});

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

String _formatTime12h(BuildContext context, String raw) {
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
