import 'package:dio/dio.dart';

class VolvoApiService {
  final Dio _dio;

  VolvoApiService(this._dio);

  // ==================== AUTH ====================

  Future<Response> signup({
    required String email,
    required String mobile,
    required String password,
    required String password2,
    required String firstName,
    required String lastName,
  }) =>
      _dio.post('/signup', data: {
        'email': email,
        'mobile': mobile,
        'password': password,
        'password2': password2,
        'first_name': firstName,
        'last_name': lastName,
      });

  Future<Response> login({
    required String mobile,
    required String password,
  }) =>
      _dio.post('/login', data: {
        'mobile': mobile,
        'password': password,
      });

  /// Public: whether [mobile] is already registered (before SMS OTP on sign-up).
  Future<Response> checkMobileRegistered({required String mobileE164}) =>
      _dio.get(
        '/check_mobile',
        queryParameters: {'mobile': mobileE164},
      );

  /// After Firebase Phone Auth — send ID token and same E.164 [mobile] as used in Firebase.
  Future<Response> firebaseLogin({
    required String mobile,
    required String idToken,
    String firstName = '',
    String lastName = '',
    String? email,
  }) =>
      _dio.post('/firebase_login', data: {
        'mobile': mobile,
        'id_token': idToken,
        'first_name': firstName,
        'last_name': lastName,
        if (email != null && email.isNotEmpty) 'email': email,
      });

  /// Social auth: verify Firebase token from Apple/Google, check if user exists by email.
  Future<Response> socialAuthCheck({required String idToken}) =>
      _dio.post('/social_auth_check', data: {
        'id_token': idToken,
      });

  Future<Response> getProfile() => _dio.get('/profile');

  /// Public app config: hotline, theming, default points, etc.
  Future<Response> getSiteContactSettings() => _dio.get('/site_contact_settings');

  Future<Response> updateProfile({
    required String email,
    required String mobile,
    required String firstName,
    required String lastName,
    String? avatar,
  }) =>
      _dio.post('/update_profile', data: {
        'email': email,
        'mobile': mobile,
        'first_name': firstName,
        'last_name': lastName,
        if (avatar != null) 'avatar': avatar,
      });

  Future<Response> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confPassword,
  }) =>
      _dio.post('/change_password', data: {
        'old_password': oldPassword,
        'new_password': newPassword,
        'conf_password': confPassword,
      });

  /// Persists the device FCM token on the user (requires Authorization).
  Future<Response> updateFcmToken({required String fcmToken}) =>
      _dio.post('/notification_token', data: {'fcm_token': fcmToken});

  /// Soft-delete: deactivate account; data kept until admin restores access.
  Future<Response> deleteAccount() => _dio.post('/delete_account');

  // ==================== CARS ====================

  Future<Response> listCarModels() => _dio.get('/list_car_model');

  /// Public: home promo carousel slides (dashboard-managed).
  Future<Response> listHomeBanners() => _dio.get('/home_banners');

  Future<Response> addUserCar({
    required int carModel,
    required int modelYear,
    required String chassisNumber,
    required String plateNumber,
    String? carRegistrationFrontUrl,
    String? carRegistrationBackUrl,
    String? driverLicenseFrontUrl,
    String? driverLicenseBackUrl,
  }) =>
      _dio.post('/add_user_car', data: {
        'car_model': carModel,
        'model_year': modelYear,
        'chassis_number': chassisNumber,
        'plate_number': plateNumber,
        if (carRegistrationFrontUrl != null &&
            carRegistrationFrontUrl.isNotEmpty)
          'car_registration_front_url': carRegistrationFrontUrl,
        if (carRegistrationBackUrl != null && carRegistrationBackUrl.isNotEmpty)
          'car_registration_back_url': carRegistrationBackUrl,
        if (driverLicenseFrontUrl != null &&
            driverLicenseFrontUrl.isNotEmpty)
          'driver_license_front_url': driverLicenseFrontUrl,
        if (driverLicenseBackUrl != null && driverLicenseBackUrl.isNotEmpty)
          'driver_license_back_url': driverLicenseBackUrl,
      });

  Future<Response> listUserCars() => _dio.get('/list_user_cars');

  Future<Response> updateUserCar({
    required int id,
    required int carModel,
    required int modelYear,
    required String chassisNumber,
    required String plateNumber,
    String? carRegistrationFrontUrl,
    String? carRegistrationBackUrl,
    String? driverLicenseFrontUrl,
    String? driverLicenseBackUrl,
  }) =>
      _dio.patch('/user_car/$id', data: {
        'car_model': carModel,
        'model_year': modelYear,
        'chassis_number': chassisNumber,
        'plate_number': plateNumber,
        if (carRegistrationFrontUrl != null &&
            carRegistrationFrontUrl.isNotEmpty)
          'car_registration_front_url': carRegistrationFrontUrl,
        if (carRegistrationBackUrl != null && carRegistrationBackUrl.isNotEmpty)
          'car_registration_back_url': carRegistrationBackUrl,
        if (driverLicenseFrontUrl != null &&
            driverLicenseFrontUrl.isNotEmpty)
          'driver_license_front_url': driverLicenseFrontUrl,
        if (driverLicenseBackUrl != null && driverLicenseBackUrl.isNotEmpty)
          'driver_license_back_url': driverLicenseBackUrl,
      });

  Future<Response> deleteUserCar(int id) => _dio.delete('/user_car/$id');

  Future<Response> listMyNotifications() => _dio.get('/my_notifications');

  Future<Response> markNotificationRead(int id) =>
      _dio.post('/my_notifications/$id/read');

  // ==================== BRANCHES & SLOTS ====================

  Future<Response> listBranches({bool forBooking = false}) => _dio.get(
        '/list_branches',
        queryParameters: forBooking ? {'book_service': '1'} : null,
      );

  Future<Response> listBranchSlots() => _dio.get('/list_branches_slot');

  Future<Response> listAvailableTimes({
    required int branchId,
    required String date,
  }) =>
      _dio.get('/list_available_times', queryParameters: {
        'branch_id': branchId,
        'date': date,
      });

  // ==================== SERVICES ====================

  Future<Response> listServices({int? categoryId, int? carModelId}) {
    final qp = <String, dynamic>{};
    if (categoryId != null) qp['category_id'] = categoryId;
    if (carModelId != null) qp['car_model_id'] = carModelId;
    return _dio.get(
      '/list_services',
      queryParameters: qp.isEmpty ? null : qp,
    );
  }

  Future<Response> listServiceCategories() => _dio.get('/list_service_categories');

  Future<Response> listServiceItems({int? serviceId}) => _dio.get(
        '/list_service_items',
        queryParameters: serviceId != null ? {'service_id': serviceId} : null,
      );

  Future<Response> bookService({
    required List<int> services,
    required int timeId,
    required int userCar,
    required int branchId,
    required String date,
    int slotIndex = 0,
    String? customerNote,
    List<Map<String, dynamic>>? serviceItemSelections,
  }) =>
      _dio.post('/book_a_service', data: {
        'services': services,
        'time_id': timeId,
        'user_car': userCar,
        'branch_id': branchId,
        'date': date,
        'slot_index': slotIndex,
        if (customerNote != null && customerNote.isNotEmpty)
          'customer_note': customerNote,
        'service_item_selections': serviceItemSelections ?? <Map<String, dynamic>>[],
      });

  // ==================== ACCESSORIES & OFFERS ====================

  Future<Response> listAccessories() => _dio.get('/list_accessories');

  Future<Response> listOffers() => _dio.get('/list_offers');

  Future<Response> bookAccessories({
    required int accessories,
    required int branch,
    required String date,
  }) =>
      _dio.post('/book_accessories', data: {
        'accessories': accessories,
        'branch': branch,
        'date': date,
      });

  // ==================== USED CARS ====================

  Future<Response> listUsedCars() => _dio.get('/list_used_cars');

  Future<Response> bookUsedCar({
    required int usedCars,
    required String date,
  }) =>
      _dio.post('/book_used_cars', data: {
        'used_cars': usedCars,
        'date': date,
      });

  // ==================== HISTORY & LOYALTY ====================

  Future<Response> myHistory() => _dio.get('/my_history');

  Future<Response> myServiceBookings() => _dio.get('/my_service_bookings');

  Future<Response> loyaltyLevel() => _dio.get('/loyalty_level');

  Future<Response> redeemPoints({
    required int serviceId,
    required int price,
  }) =>
      _dio.post('/redeem_points', data: {
        'service_id': serviceId,
        'price': price,
      });

  // ==================== OTHER ====================

  Future<Response> maintenanceSchedule({
    int? carModelId,
    int? maintenanceTypeId,
  }) {
    final q = <String, dynamic>{};
    if (carModelId != null) q['car_model_id'] = carModelId;
    if (maintenanceTypeId != null) q['maintenance_type_id'] = maintenanceTypeId;
    return _dio.get(
      '/maintenance_schedule',
      queryParameters: q.isEmpty ? null : q,
    );
  }

  Future<Response> maintenanceScheduleTypes() =>
      _dio.get('/maintenance_schedule_types');

  Future<Response> listAboutUs() => _dio.get('/list_aboutus');

  Future<Response> feedback({
    required int carModel,
    required String fullname,
    required String email,
    required String phoneNumber,
    required String feedbackSubject,
    required String feedbackDetails,
  }) =>
      _dio.post('/feedback', data: {
        'car_model': carModel,
        'fullname': fullname,
        'email': email,
        'phone_number': phoneNumber,
        'feedback_subject': feedbackSubject,
        'feedback_details': feedbackDetails,
      });

  Future<Response> contactUs({
    required int carModel,
    required String fullname,
    required String email,
    required String phoneNumber,
    required String inquiryDetails,
  }) =>
      _dio.post('/contact_us', data: {
        'car_model': carModel,
        'fullname': fullname,
        'email': email,
        'phone_number': phoneNumber,
        'inquiry_details': inquiryDetails,
      });

  Future<Response> createTechnicalAssistant({
    required String question,
  }) =>
      _dio.post('/create_technical_assistant', data: {
        'question': question,
      });

  Future<Response> listTechnicalAssistant() =>
      _dio.get('/list_technical_assistant');

  Future<Response> roadHelp({
    required String langtiude,
    required String latitude,
    required int car,
  }) =>
      _dio.post('/road_help', data: {
        'langtiude': langtiude,
        'latitude': latitude,
        'car': car,
      });
}
