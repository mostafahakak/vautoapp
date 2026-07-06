import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/data/models/notification_models.dart';

class VolvoDataState {
  final List<CarModelData> carModels;
  final List<UserCarData> userCars;
  final List<BranchData> branches;

  /// Branches allowed for “Book a service” (Katameya / October filter from API).
  final List<BranchData> bookingBranches;
  final List<ServiceData> services;
  final List<ServiceCategoryData> serviceCategories;
  final List<ServiceItemData> serviceItems;
  final List<AccessoryData> accessories;
  final List<AccessoryData> offers;
  final List<UsedCarData> usedCars;
  final List<HistoryData> history;
  final List<ServiceBookingData> serviceBookings;
  final List<LoyaltyLevelData> loyaltyLevels;
  final List<TechnicalAssistantData> technicalAssistants;
  final List<TimingData> availableTimes;
  final List<MaintenanceScheduleData> maintenanceSchedules;
  final List<MaintenanceScheduleTypeData> maintenanceScheduleTypes;
  final List<AboutUsData> aboutUs;
  final List<UserNotificationData> notifications;
  final List<HomeBannerData> homeBanners;
  final String whatsappE164;
  final String techHotlineE164;
  final List<WinchContactData> winchContacts;
  final bool isLoading;

  const VolvoDataState({
    this.carModels = const [],
    this.userCars = const [],
    this.branches = const [],
    this.bookingBranches = const [],
    this.services = const [],
    this.serviceCategories = const [],
    this.serviceItems = const [],
    this.accessories = const [],
    this.offers = const [],
    this.usedCars = const [],
    this.history = const [],
    this.serviceBookings = const [],
    this.loyaltyLevels = const [],
    this.technicalAssistants = const [],
    this.availableTimes = const [],
    this.maintenanceSchedules = const [],
    this.maintenanceScheduleTypes = const [],
    this.aboutUs = const [],
    this.notifications = const [],
    this.homeBanners = const [],
    this.whatsappE164 = '',
    this.techHotlineE164 = '',
    this.winchContacts = const [],
    this.isLoading = false,
  });

  VolvoDataState copyWith({
    List<CarModelData>? carModels,
    List<UserCarData>? userCars,
    List<BranchData>? branches,
    List<BranchData>? bookingBranches,
    List<ServiceData>? services,
    List<ServiceCategoryData>? serviceCategories,
    List<ServiceItemData>? serviceItems,
    List<AccessoryData>? accessories,
    List<AccessoryData>? offers,
    List<UsedCarData>? usedCars,
    List<HistoryData>? history,
    List<ServiceBookingData>? serviceBookings,
    List<LoyaltyLevelData>? loyaltyLevels,
    List<TechnicalAssistantData>? technicalAssistants,
    List<TimingData>? availableTimes,
    List<MaintenanceScheduleData>? maintenanceSchedules,
    List<MaintenanceScheduleTypeData>? maintenanceScheduleTypes,
    List<AboutUsData>? aboutUs,
    List<UserNotificationData>? notifications,
    List<HomeBannerData>? homeBanners,
    String? whatsappE164,
    String? techHotlineE164,
    List<WinchContactData>? winchContacts,
    bool? isLoading,
  }) {
    return VolvoDataState(
      carModels: carModels ?? this.carModels,
      userCars: userCars ?? this.userCars,
      branches: branches ?? this.branches,
      bookingBranches: bookingBranches ?? this.bookingBranches,
      services: services ?? this.services,
      serviceCategories: serviceCategories ?? this.serviceCategories,
      serviceItems: serviceItems ?? this.serviceItems,
      accessories: accessories ?? this.accessories,
      offers: offers ?? this.offers,
      usedCars: usedCars ?? this.usedCars,
      history: history ?? this.history,
      serviceBookings: serviceBookings ?? this.serviceBookings,
      loyaltyLevels: loyaltyLevels ?? this.loyaltyLevels,
      technicalAssistants: technicalAssistants ?? this.technicalAssistants,
      availableTimes: availableTimes ?? this.availableTimes,
      maintenanceSchedules: maintenanceSchedules ?? this.maintenanceSchedules,
      maintenanceScheduleTypes:
          maintenanceScheduleTypes ?? this.maintenanceScheduleTypes,
      aboutUs: aboutUs ?? this.aboutUs,
      notifications: notifications ?? this.notifications,
      homeBanners: homeBanners ?? this.homeBanners,
      whatsappE164: whatsappE164 ?? this.whatsappE164,
      techHotlineE164: techHotlineE164 ?? this.techHotlineE164,
      winchContacts: winchContacts ?? this.winchContacts,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  Map<String, dynamic> toJson() => {};

  factory VolvoDataState.fromJson(Map<String, dynamic> json) {
    return const VolvoDataState();
  }
}
