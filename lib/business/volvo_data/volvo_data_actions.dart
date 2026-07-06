import 'package:async_redux/async_redux.dart';
import 'package:dio/dio.dart';
import 'package:volvo/business/base/app_state.dart';
import 'package:volvo/data/datasources/remote/volvo_api_service.dart';
import 'package:volvo/data/injector.dart';
import 'package:volvo/data/models/car_models.dart';
import 'package:volvo/data/models/notification_models.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/data/utils/api_errors.dart';

void _ensureSuccess(Response response, {String fallback = 'Request failed'}) {
  final code = response.statusCode;
  if (code != null && code >= 200 && code < 300) return;
  throw UserException(parseDjangoRestError(response.data, fallback: fallback));
}

class FetchCarModelsAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listCarModels();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, CarModelData.fromJson)
          ..sort((a, b) {
            final byOrder = a.sortOrder.compareTo(b.sortOrder);
            if (byOrder != 0) return byOrder;
            return a.id.compareTo(b.id);
          });
        return state.copyWith(
          volvoData: state.volvoData.copyWith(carModels: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchHomeBannersAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listHomeBanners();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, HomeBannerData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(homeBanners: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchUserCarsAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listUserCars();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, UserCarData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(userCars: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class AddUserCarAction extends ReduxAction<AppState> {
  final int carModel;
  final int modelYear;
  final String chassisNumber;
  final String plateNumber;
  final String? carRegistrationFrontUrl;
  final String? carRegistrationBackUrl;
  final String? driverLicenseFrontUrl;
  final String? driverLicenseBackUrl;

  AddUserCarAction({
    required this.carModel,
    required this.modelYear,
    required this.chassisNumber,
    required this.plateNumber,
    this.carRegistrationFrontUrl,
    this.carRegistrationBackUrl,
    this.driverLicenseFrontUrl,
    this.driverLicenseBackUrl,
  });

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.addUserCar(
        carModel: carModel,
        modelYear: modelYear,
        chassisNumber: chassisNumber,
        plateNumber: plateNumber,
        carRegistrationFrontUrl: carRegistrationFrontUrl,
        carRegistrationBackUrl: carRegistrationBackUrl,
        driverLicenseFrontUrl: driverLicenseFrontUrl,
        driverLicenseBackUrl: driverLicenseBackUrl,
      );
      _ensureSuccess(response, fallback: 'Could not add vehicle');
      dispatch(FetchUserCarsAction());
    } on DioError catch (e) {
      throw UserException(
          parseDjangoRestError(e.response?.data, fallback: 'Could not add vehicle'));
    }
    return null;
  }
}

class UpdateUserCarAction extends ReduxAction<AppState> {
  final int id;
  final int carModel;
  final int modelYear;
  final String chassisNumber;
  final String plateNumber;
  final String? carRegistrationFrontUrl;
  final String? carRegistrationBackUrl;
  final String? driverLicenseFrontUrl;
  final String? driverLicenseBackUrl;

  UpdateUserCarAction({
    required this.id,
    required this.carModel,
    required this.modelYear,
    required this.chassisNumber,
    required this.plateNumber,
    this.carRegistrationFrontUrl,
    this.carRegistrationBackUrl,
    this.driverLicenseFrontUrl,
    this.driverLicenseBackUrl,
  });

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.updateUserCar(
        id: id,
        carModel: carModel,
        modelYear: modelYear,
        chassisNumber: chassisNumber,
        plateNumber: plateNumber,
        carRegistrationFrontUrl: carRegistrationFrontUrl,
        carRegistrationBackUrl: carRegistrationBackUrl,
        driverLicenseFrontUrl: driverLicenseFrontUrl,
        driverLicenseBackUrl: driverLicenseBackUrl,
      );
      _ensureSuccess(response, fallback: 'Could not update vehicle');
      dispatch(FetchUserCarsAction());
    } on DioError catch (e) {
      throw UserException(parseDjangoRestError(e.response?.data,
          fallback: 'Could not update vehicle'));
    }
    return null;
  }
}

class DeleteUserCarAction extends ReduxAction<AppState> {
  final int id;

  DeleteUserCarAction(this.id);

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.deleteUserCar(id);
      _ensureSuccess(response, fallback: 'Could not remove vehicle');
      dispatch(FetchUserCarsAction());
    } on DioError catch (e) {
      throw UserException(parseDjangoRestError(e.response?.data,
          fallback: 'Could not remove vehicle'));
    }
    return null;
  }
}

class FetchNotificationsAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listMyNotifications();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(
            response.data, UserNotificationData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(notifications: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class MarkNotificationReadAction extends ReduxAction<AppState> {
  final int notificationId;

  MarkNotificationReadAction(this.notificationId);

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.markNotificationRead(notificationId);
      _ensureSuccess(response, fallback: 'Could not update notification');
      dispatch(FetchNotificationsAction());
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchBranchesAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listBranches();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, BranchData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(branches: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchBookingBranchesAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listBranches(forBooking: true);
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, BranchData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(bookingBranches: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchServicesAction extends ReduxAction<AppState> {
  final int? categoryId;
  final int? carModelId;
  FetchServicesAction({this.categoryId, this.carModelId});

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listServices(
        categoryId: categoryId,
        carModelId: carModelId,
      );
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, ServiceData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(services: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchServiceCategoriesAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listServiceCategories();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, ServiceCategoryData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(serviceCategories: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchServiceItemsAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listServiceItems();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, ServiceItemData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(serviceItems: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchAccessoriesAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listAccessories();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, AccessoryData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(accessories: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchOffersAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listOffers();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, AccessoryData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(offers: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchUsedCarsAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listUsedCars();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, UsedCarData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(usedCars: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchHistoryAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.myHistory();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, HistoryData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(history: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchServiceBookingsAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.myServiceBookings();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, ServiceBookingData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(serviceBookings: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchLoyaltyLevelsAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.loyaltyLevel();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, LoyaltyLevelData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(loyaltyLevels: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchAvailableTimesAction extends ReduxAction<AppState> {
  final int branchId;
  final String date;

  FetchAvailableTimesAction({required this.branchId, required this.date});

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listAvailableTimes(
        branchId: branchId,
        date: date,
      );
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, TimingData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(availableTimes: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return state.copyWith(
      volvoData: state.volvoData.copyWith(availableTimes: []),
    );
  }
}

class FetchMaintenanceScheduleTypesAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.maintenanceScheduleTypes();
      if (response.statusCode == 200) {
        final list =
            mapVolvoDataList(response.data, MaintenanceScheduleTypeData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(maintenanceScheduleTypes: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class ClearMaintenanceSchedulesAction extends ReduxAction<AppState> {
  @override
  AppState reduce() {
    return state.copyWith(
      volvoData: state.volvoData.copyWith(maintenanceSchedules: []),
    );
  }
}

class FetchMaintenanceScheduleAction extends ReduxAction<AppState> {
  final int? carModelId;
  final int? maintenanceTypeId;

  FetchMaintenanceScheduleAction({
    this.carModelId,
    this.maintenanceTypeId,
  });

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.maintenanceSchedule(
        carModelId: carModelId,
        maintenanceTypeId: maintenanceTypeId,
      );
      if (response.statusCode == 200) {
        final list =
            mapVolvoDataList(response.data, MaintenanceScheduleData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(maintenanceSchedules: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchAboutUsAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listAboutUs();
      if (response.statusCode == 200) {
        final list = mapVolvoDataList(response.data, AboutUsData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(aboutUs: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class FetchTechnicalAssistantsAction extends ReduxAction<AppState> {
  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.listTechnicalAssistant();
      if (response.statusCode == 200) {
        final list =
            mapVolvoDataList(response.data, TechnicalAssistantData.fromJson);
        return state.copyWith(
          volvoData: state.volvoData.copyWith(technicalAssistants: list),
        );
      }
    } on DioError catch (_) {
    } catch (_) {}
    return null;
  }
}

class BookServiceAction extends ReduxAction<AppState> {
  final List<int> services;
  final int timeId;
  final int userCar;
  final int branchId;
  final String date;
  final int slotIndex;
  final String? customerNote;
  final List<Map<String, dynamic>>? serviceItemSelections;

  BookServiceAction({
    required this.services,
    required this.timeId,
    required this.userCar,
    required this.branchId,
    required this.date,
    this.slotIndex = 0,
    this.customerNote,
    this.serviceItemSelections,
  });

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.bookService(
        services: services,
        timeId: timeId,
        userCar: userCar,
        branchId: branchId,
        date: date,
        slotIndex: slotIndex,
        customerNote: customerNote,
        serviceItemSelections: serviceItemSelections,
      );
      _ensureSuccess(response, fallback: 'Could not book service');
      dispatch(FetchServiceBookingsAction());
    } on DioError catch (e) {
      throw UserException(parseDjangoRestError(
          e.response?.data, fallback: 'Could not book service'));
    }
    return null;
  }
}

class BookUsedCarAction extends ReduxAction<AppState> {
  final int usedCars;
  final String date;

  BookUsedCarAction({required this.usedCars, required this.date});

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.bookUsedCar(usedCars: usedCars, date: date);
      _ensureSuccess(response, fallback: 'Could not book used car');
    } on DioError catch (e) {
      throw UserException(parseDjangoRestError(
          e.response?.data, fallback: 'Could not book used car'));
    }
    return null;
  }
}

class BookAccessoriesAction extends ReduxAction<AppState> {
  final int accessories;
  final int branch;
  final String date;

  BookAccessoriesAction({
    required this.accessories,
    required this.branch,
    required this.date,
  });

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.bookAccessories(
        accessories: accessories,
        branch: branch,
        date: date,
      );
      _ensureSuccess(response, fallback: 'Could not book accessories');
    } on DioError catch (e) {
      throw UserException(parseDjangoRestError(
          e.response?.data, fallback: 'Could not book accessories'));
    }
    return null;
  }
}

class SubmitFeedbackAction extends ReduxAction<AppState> {
  final int carModel;
  final String fullname;
  final String email;
  final String phoneNumber;
  final String feedbackSubject;
  final String feedbackDetails;

  SubmitFeedbackAction({
    required this.carModel,
    required this.fullname,
    required this.email,
    required this.phoneNumber,
    required this.feedbackSubject,
    required this.feedbackDetails,
  });

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response = await api.feedback(
        carModel: carModel,
        fullname: fullname,
        email: email,
        phoneNumber: phoneNumber,
        feedbackSubject: feedbackSubject,
        feedbackDetails: feedbackDetails,
      );
      _ensureSuccess(response, fallback: 'Could not send feedback');
    } on DioError catch (e) {
      throw UserException(parseDjangoRestError(
          e.response?.data, fallback: 'Could not send feedback'));
    }
    return null;
  }
}

class RoadHelpAction extends ReduxAction<AppState> {
  final String langtiude;
  final String latitude;
  final int car;

  RoadHelpAction({
    required this.langtiude,
    required this.latitude,
    required this.car,
  });

  @override
  Future<AppState?> reduce() async {
    try {
      final api = locator<VolvoApiService>();
      final response =
          await api.roadHelp(langtiude: langtiude, latitude: latitude, car: car);
      _ensureSuccess(response, fallback: 'Could not request road help');
    } on DioError catch (e) {
      throw UserException(parseDjangoRestError(
          e.response?.data, fallback: 'Could not request road help'));
    }
    return null;
  }
}
