int _jsonInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is Map && v['id'] != null) return _jsonInt(v['id']);
  return int.tryParse(v.toString()) ?? 0;
}

int? _jsonIntNullable(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

class CarModelData {
  final int id;
  final String carModel;
  final String? image;
  final int? yearFrom;
  final int? yearTo;
  final String? modelType;
  final String? details;
  final int sortOrder;

  CarModelData({
    required this.id,
    required this.carModel,
    this.image,
    this.yearFrom,
    this.yearTo,
    this.modelType,
    this.details,
    this.sortOrder = 0,
  });

  factory CarModelData.fromJson(Map<String, dynamic> json) {
    return CarModelData(
      id: _jsonInt(json['id']),
      carModel: json['car_model']?.toString() ?? '',
      image: json['image']?.toString(),
      yearFrom: _jsonIntNullable(json['year_from']),
      yearTo: _jsonIntNullable(json['year_to']),
      modelType: json['model_type']?.toString(),
      details: json['details']?.toString(),
      sortOrder: _jsonInt(json['sort_order']),
    );
  }
}

class UserCarData {
  final int id;
  final int modelYear;
  final String chassisNumber;
  final String plateNumber;
  final String? carDocumentFront;
  final String? carDocumentBack;
  final String? carRegistrationFrontUrl;
  final String? carRegistrationBackUrl;
  final String? driverLicenseFrontUrl;
  final String? driverLicenseBackUrl;
  final int user;
  final int carModel;
  /// Set by the dealer in the admin dashboard. Only verified cars can be used in Book a service.
  final bool isVerified;
  /// Dealer may allow editing a verified vehicle from the dashboard.
  final bool allowUserEdit;

  UserCarData({
    required this.id,
    required this.modelYear,
    required this.chassisNumber,
    required this.plateNumber,
    this.carDocumentFront,
    this.carDocumentBack,
    this.carRegistrationFrontUrl,
    this.carRegistrationBackUrl,
    this.driverLicenseFrontUrl,
    this.driverLicenseBackUrl,
    required this.user,
    required this.carModel,
    this.isVerified = false,
    this.allowUserEdit = false,
  });

  bool get canEditOrDelete => !isVerified || allowUserEdit;

  factory UserCarData.fromJson(Map<String, dynamic> json) {
    return UserCarData(
      id: _jsonInt(json['id']),
      modelYear: _jsonInt(json['model_year']),
      chassisNumber: json['chassis_number']?.toString() ?? '',
      plateNumber: json['plate_number']?.toString() ?? '',
      carDocumentFront: json['car_document_front']?.toString(),
      carDocumentBack: json['car_document_back']?.toString(),
      carRegistrationFrontUrl: json['car_registration_front_url']?.toString(),
      carRegistrationBackUrl: json['car_registration_back_url']?.toString(),
      driverLicenseFrontUrl: json['driver_license_front_url']?.toString(),
      driverLicenseBackUrl: json['driver_license_back_url']?.toString(),
      user: _jsonInt(json['user']),
      carModel: _jsonInt(json['car_model']),
      isVerified: json['is_verified'] == true,
      allowUserEdit: json['allow_user_edit'] == true,
    );
  }
}

/// Home screen promo carousel — from GET /api/home_banners
class HomeBannerData {
  final int id;
  final String label;
  final String text;
  final String? image;

  HomeBannerData({
    required this.id,
    required this.label,
    this.text = '',
    this.image,
  });

  factory HomeBannerData.fromJson(Map<String, dynamic> json) {
    return HomeBannerData(
      id: _jsonInt(json['id']),
      label: json['label']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      image: json['image']?.toString(),
    );
  }
}
