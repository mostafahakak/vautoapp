import 'package:volvo/data/models/car_models.dart';

int _jsonIntField(dynamic v, [int defaultValue = 0]) {
  if (v == null) return defaultValue;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? defaultValue;
}

double? _jsonDoubleOrNull(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

int? _jsonIntOrNullField(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is Map) return _jsonIntField(v['id']);
  return int.tryParse(v.toString());
}

class WinchContactData {
  final String name;
  final String phoneE164;

  const WinchContactData({
    this.name = '',
    this.phoneE164 = '',
  });

  factory WinchContactData.fromJson(Map<String, dynamic> json) {
    final area = (json['area'] ?? json['name'])?.toString().trim() ?? '';
    return WinchContactData(
      name: area,
      phoneE164: (json['phone_e164'] ?? json['phone'])?.toString().trim() ?? '',
    );
  }
}

class ServiceCategoryData {
  final int id;
  final String name;
  final String nameAr;
  final String? icon;
  final int sortOrder;

  ServiceCategoryData({
    required this.id,
    required this.name,
    this.nameAr = '',
    this.icon,
    this.sortOrder = 0,
  });

  factory ServiceCategoryData.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryData(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      nameAr: json['name_ar']?.toString() ?? '',
      icon: json['icon']?.toString(),
      sortOrder: json['sort_order'] is int
          ? json['sort_order'] as int
          : int.tryParse('${json['sort_order']}') ?? 0,
    );
  }
}

class ServiceItemData {
  final int id;
  final String name;
  final String nameAr;
  final String description;
  final int? price;

  ServiceItemData({
    required this.id,
    required this.name,
    this.nameAr = '',
    this.description = '',
    this.price,
  });

  factory ServiceItemData.fromJson(Map<String, dynamic> json) {
    return ServiceItemData(
      id: _jsonIntField(json['id']),
      name: json['name']?.toString() ?? '',
      nameAr: json['name_ar']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: _jsonIntOrNullField(json['price']),
    );
  }
}

class ServiceData {
  final int id;
  final int price;
  final int minPrice;
  final int maxPrice;
  final String name;
  final String nameAr;
  final String? icons;
  final int points;

  /// When set, this service is only bookable at this branch id (e.g. سمكرة و دهان — Katameya).
  final int? onlyAtBranchId;
  final String lineItemsAr;
  final String priceNoteAr;
  final int? categoryId;
  final String categoryName;
  final String categoryNameAr;
  final String branchName;
  final String description;
  final String descriptionAr;
  final List<ServiceItemData> items;
  final List<CarModelData> compatibleWith;
  final int? sourceMaintenanceId;

  ServiceData({
    required this.id,
    required this.price,
    required this.minPrice,
    required this.maxPrice,
    required this.name,
    this.nameAr = '',
    this.icons,
    required this.points,
    this.onlyAtBranchId,
    this.lineItemsAr = '',
    this.priceNoteAr = '',
    this.categoryId,
    this.categoryName = '',
    this.categoryNameAr = '',
    this.branchName = '',
    this.description = '',
    this.descriptionAr = '',
    this.items = const [],
    this.compatibleWith = const [],
    this.sourceMaintenanceId,
  });

  factory ServiceData.fromJson(Map<String, dynamic> json) {
    final only = json['only_at_branch'];
    final cat = json['category'];
    final rawItems = json['items_detail'] as List?;
    final items = <ServiceItemData>[];
    if (rawItems != null) {
      for (final e in rawItems) {
        if (e is Map) {
          items.add(ServiceItemData.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }
    final rawCompat = json['compatible_with_models'] as List?;
    final compat = <CarModelData>[];
    if (rawCompat != null) {
      for (final e in rawCompat) {
        if (e is Map) {
          try {
            compat.add(CarModelData.fromJson(Map<String, dynamic>.from(e)));
          } catch (_) {}
        }
      }
    }
    return ServiceData(
      id: _jsonIntField(json['id']),
      price: _jsonIntField(json['price']),
      minPrice: _jsonIntField(json['min_price']),
      maxPrice: _jsonIntField(json['max_price']),
      name: json['name']?.toString() ?? '',
      nameAr: json['name_ar']?.toString() ?? '',
      icons: json['icons']?.toString(),
      points: _jsonIntField(json['points']),
      onlyAtBranchId: _jsonIntOrNullField(only),
      lineItemsAr: json['line_items_ar']?.toString() ?? '',
      priceNoteAr: json['price_note_ar']?.toString() ?? '',
      categoryId: _jsonIntOrNullField(cat),
      categoryName: json['category_name']?.toString() ?? '',
      categoryNameAr: json['category_name_ar']?.toString() ?? '',
      branchName: json['branch_name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      descriptionAr: json['description_ar']?.toString() ?? '',
      items: items,
      compatibleWith: compat,
      sourceMaintenanceId: _jsonIntOrNullField(json['source_maintenance']),
    );
  }
}

class BranchData {
  final int id;
  final String name;
  final int? mobile1;
  final int? mobile2;
  final String latitude;
  final String langitude;
  final String address;
  final String description;
  final String? mapsUrl;

  BranchData({
    required this.id,
    required this.name,
    this.mobile1,
    this.mobile2,
    required this.latitude,
    required this.langitude,
    required this.address,
    this.description = '',
    this.mapsUrl,
  });

  factory BranchData.fromJson(Map<String, dynamic> json) {
    return BranchData(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      mobile1: json['mobile1'] is int
          ? json['mobile1'] as int
          : int.tryParse('${json['mobile1']}'),
      mobile2: json['mobile2'] is int
          ? json['mobile2'] as int
          : int.tryParse('${json['mobile2']}'),
      latitude: json['latitude']?.toString() ?? '',
      langitude: json['langitude']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      mapsUrl: json['maps_url']?.toString(),
    );
  }
}

class BranchSlotData {
  final int id;
  final int slotNumber;
  final int branch;

  BranchSlotData(
      {required this.id, required this.slotNumber, required this.branch});

  factory BranchSlotData.fromJson(Map<String, dynamic> json) {
    return BranchSlotData(
      id: json['id'] ?? 0,
      slotNumber: json['slot_number'] ?? 0,
      branch: json['branch'] ?? 0,
    );
  }
}

class BookingSlotInfo {
  final int slotIndex;
  final bool available;

  BookingSlotInfo({required this.slotIndex, required this.available});

  factory BookingSlotInfo.fromJson(Map<String, dynamic> json) {
    return BookingSlotInfo(
      slotIndex: json['slot_index'] ?? 0,
      available: json['available'] != false,
    );
  }
}

class TimingData {
  final int id;
  final String time;
  final int branch;
  final bool available;
  final List<BookingSlotInfo> slots;

  TimingData({
    required this.id,
    required this.time,
    required this.branch,
    this.available = true,
    this.slots = const [],
  });

  factory TimingData.fromJson(Map<String, dynamic> json) {
    final raw = json['slots'];
    List<BookingSlotInfo> slotList = [];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          try {
            slotList
                .add(BookingSlotInfo.fromJson(Map<String, dynamic>.from(e)));
          } catch (_) {}
        }
      }
    }
    return TimingData(
      id: json['id'] ?? 0,
      time: json['time']?.toString() ?? '',
      branch: json['branch'] ?? 0,
      available: json['available'] ?? true,
      slots: slotList,
    );
  }
}

class BookingData {
  final int id;
  final String date;
  final bool status;
  final int? userCar;
  final int? branch;
  final int? time;
  final List<int> service;

  BookingData({
    required this.id,
    required this.date,
    required this.status,
    this.userCar,
    this.branch,
    this.time,
    required this.service,
  });

  factory BookingData.fromJson(Map<String, dynamic> json) {
    return BookingData(
      id: json['id'] ?? 0,
      date: json['date'] ?? '',
      status: json['status'] ?? false,
      userCar: json['user_car'],
      branch: json['branch'],
      time: json['time'],
      service: (json['service'] as List?)?.map((e) => e as int).toList() ?? [],
    );
  }
}

class AccessoryData {
  final int id;
  final String title;
  final String about;
  final int? price;
  final int discount;
  final double? priceAfter;
  final List<CarModelData> compatibleWith;
  final String? imageUrl;
  final List<String> galleryUrls;
  final String? videoUrl;

  AccessoryData({
    required this.id,
    required this.title,
    required this.about,
    this.price,
    required this.discount,
    this.priceAfter,
    required this.compatibleWith,
    this.imageUrl,
    this.galleryUrls = const [],
    this.videoUrl,
  });

  factory AccessoryData.fromJson(Map<String, dynamic> json) {
    final rawCompat = json['compatible_with'] as List?;
    final compat = <CarModelData>[];
    if (rawCompat != null) {
      for (final e in rawCompat) {
        if (e is Map) {
          try {
            compat.add(CarModelData.fromJson(Map<String, dynamic>.from(e)));
          } catch (_) {}
        } else if (e is int) {
          compat.add(CarModelData(id: e, carModel: ''));
        } else if (e is num) {
          compat.add(CarModelData(id: e.toInt(), carModel: ''));
        }
      }
    }
    final gallery = <String>[];
    final rawG = json['gallery'];
    if (rawG is List) {
      for (final e in rawG) {
        final s = e?.toString().trim();
        if (s != null && s.isNotEmpty) gallery.add(s);
      }
    }
    final rawImg = json['image']?.toString().trim();
    if (gallery.isEmpty && rawImg != null && rawImg.isNotEmpty) {
      gallery.add(rawImg);
    }
    final rawVid = json['video_url']?.toString().trim();
    return AccessoryData(
      id: _jsonIntField(json['id']),
      title: json['title']?.toString() ?? '',
      about: json['about']?.toString() ?? '',
      price: json['price'] == null ? null : _jsonIntField(json['price']),
      discount: _jsonIntField(json['discount']),
      priceAfter: _jsonDoubleOrNull(json['price_after']),
      compatibleWith: compat,
      imageUrl: (rawImg != null && rawImg.isNotEmpty) ? rawImg : null,
      galleryUrls: gallery,
      videoUrl: (rawVid != null && rawVid.isNotEmpty) ? rawVid : null,
    );
  }
}

class UsedCarData {
  final int id;
  final String title;
  final String description;
  final int price;
  final int carModel;
  final int branch;
  final List<UsedCarImageData> images;

  UsedCarData({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.carModel,
    required this.branch,
    required this.images,
  });

  factory UsedCarData.fromJson(Map<String, dynamic> json) {
    return UsedCarData(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? 0,
      carModel: json['car_model'] ?? 0,
      branch: json['branch'] ?? 0,
      images: (json['images'] as List?)
              ?.map((e) => UsedCarImageData.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class UsedCarImageData {
  final int id;
  final String image;

  UsedCarImageData({required this.id, required this.image});

  factory UsedCarImageData.fromJson(Map<String, dynamic> json) {
    return UsedCarImageData(
      id: json['id'] ?? 0,
      image: json['image'] ?? '',
    );
  }
}

class ServiceBookingLineData {
  final int id;
  final String name;
  final String nameAr;

  ServiceBookingLineData(
      {required this.id, required this.name, this.nameAr = ''});

  factory ServiceBookingLineData.fromJson(Map<String, dynamic> json) {
    return ServiceBookingLineData(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      nameAr: json['name_ar']?.toString() ?? '',
    );
  }
}

class ServiceBookingData {
  final int id;
  final String date;
  final String timeDisplay;
  final String branchName;
  final String workflowStatus;
  final int slotIndex;
  final String? customerNote;
  final List<ServiceBookingLineData> services;
  final String carModel;
  final String carPlate;
  final String? createdAt;

  ServiceBookingData({
    required this.id,
    required this.date,
    required this.timeDisplay,
    required this.branchName,
    required this.workflowStatus,
    required this.slotIndex,
    this.customerNote,
    required this.services,
    required this.carModel,
    required this.carPlate,
    this.createdAt,
  });

  factory ServiceBookingData.fromJson(Map<String, dynamic> json) {
    final raw = json['services'];
    final lines = <ServiceBookingLineData>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          lines.add(
              ServiceBookingLineData.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }
    return ServiceBookingData(
      id: json['id'] ?? 0,
      date: json['date']?.toString() ?? '',
      timeDisplay: json['time_display']?.toString() ?? '',
      branchName: json['branch_name']?.toString() ?? '',
      workflowStatus: json['workflow_status']?.toString() ?? '',
      slotIndex: json['slot_index'] is int
          ? json['slot_index'] as int
          : int.tryParse('${json['slot_index']}') ?? 0,
      customerNote: json['customer_note']?.toString(),
      services: lines,
      carModel: json['car_model']?.toString() ?? '',
      carPlate: json['car_plate']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
    );
  }
}

class HistoryData {
  final int id;
  final List<ServiceData> service;
  final int price;
  final String date;
  final String? file;
  final int points;

  HistoryData({
    required this.id,
    required this.service,
    required this.price,
    required this.date,
    this.file,
    required this.points,
  });

  factory HistoryData.fromJson(Map<String, dynamic> json) {
    return HistoryData(
      id: json['id'] ?? 0,
      service: (json['service'] as List?)
              ?.map((e) => ServiceData.fromJson(e))
              .toList() ??
          [],
      price: json['price'] ?? 0,
      date: json['date'] ?? '',
      file: json['file'],
      points: json['points'] ?? 0,
    );
  }
}

class LoyaltyLevelData {
  final int id;
  final String type;
  final int point;

  LoyaltyLevelData({required this.id, required this.type, required this.point});

  factory LoyaltyLevelData.fromJson(Map<String, dynamic> json) {
    return LoyaltyLevelData(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      point: json['point'] ?? 0,
    );
  }
}

class AboutUsData {
  final int id;
  final String about;

  AboutUsData({required this.id, required this.about});

  factory AboutUsData.fromJson(Map<String, dynamic> json) {
    return AboutUsData(
      id: json['id'] ?? 0,
      about: json['about'] ?? '',
    );
  }
}

class TechnicalAssistantData {
  final int id;
  final String question;
  final String? answer;
  final bool read;

  TechnicalAssistantData(
      {required this.id,
      required this.question,
      this.answer,
      required this.read});

  factory TechnicalAssistantData.fromJson(Map<String, dynamic> json) {
    return TechnicalAssistantData(
      id: json['id'] ?? 0,
      question: json['question'] ?? '',
      answer: json['answer'],
      read: json['read'] ?? false,
    );
  }
}

class MaintenanceScheduleTypeData {
  final int id;
  final String name;
  final String nameAr;
  final int sortOrder;

  MaintenanceScheduleTypeData({
    required this.id,
    required this.name,
    this.nameAr = '',
    this.sortOrder = 0,
  });

  factory MaintenanceScheduleTypeData.fromJson(Map<String, dynamic> json) {
    return MaintenanceScheduleTypeData(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      nameAr: json['name_ar']?.toString() ?? '',
      sortOrder: json['sort_order'] is int
          ? json['sort_order'] as int
          : int.tryParse('${json['sort_order'] ?? 0}') ?? 0,
    );
  }
}

class MaintenanceLineItem {
  final int id;
  final String name;
  final String nameAr;
  final int? price;

  MaintenanceLineItem({
    required this.id,
    required this.name,
    this.nameAr = '',
    this.price,
  });

  factory MaintenanceLineItem.fromJson(Map<String, dynamic> json) {
    return MaintenanceLineItem(
      id: json['id'] ?? 0,
      name: json['name']?.toString() ?? '',
      nameAr: json['name_ar']?.toString() ?? '',
      price: json['price'] is int
          ? json['price'] as int
          : int.tryParse('${json['price']}'),
    );
  }
}

class MaintenanceScheduleData {
  final int id;
  final String? description;
  final int? carModel;
  final String? carModelName;
  final int? maintenanceType;
  final String? maintenanceTypeName;
  final String? maintenanceTypeNameAr;
  final int? approximatePrice;
  final List<int> compatibleCarModelIds;
  final List<MaintenanceLineItem> serviceItemsDetail;

  MaintenanceScheduleData({
    required this.id,
    this.description,
    this.carModel,
    this.carModelName,
    this.maintenanceType,
    this.maintenanceTypeName,
    this.maintenanceTypeNameAr,
    this.approximatePrice,
    this.compatibleCarModelIds = const [],
    this.serviceItemsDetail = const [],
  });

  factory MaintenanceScheduleData.fromJson(Map<String, dynamic> json) {
    int? cm;
    final rawCm = json['car_model'];
    if (rawCm is int) {
      cm = rawCm;
    } else if (rawCm is num) {
      cm = rawCm.toInt();
    }

    List<int> cc = [];
    final rawCc = json['compatible_car_model_ids'];
    if (rawCc is List) {
      for (final e in rawCc) {
        final v = int.tryParse('$e');
        if (v != null) cc.add(v);
      }
    }

    List<MaintenanceLineItem> items = [];
    final rawSi = json['service_items_detail'];
    if (rawSi is List) {
      for (final e in rawSi) {
        if (e is Map) {
          try {
            items.add(
                MaintenanceLineItem.fromJson(Map<String, dynamic>.from(e)));
          } catch (_) {}
        }
      }
    }

    int? mt;
    final rawMt = json['maintenance_type'];
    if (rawMt is int) {
      mt = rawMt;
    } else if (rawMt is num) {
      mt = rawMt.toInt();
    }

    return MaintenanceScheduleData(
      id: json['id'] ?? 0,
      description: json['description']?.toString(),
      carModel: cm,
      carModelName: json['car_model_name']?.toString(),
      maintenanceType: mt,
      maintenanceTypeName: json['maintenance_type_name']?.toString(),
      maintenanceTypeNameAr: json['maintenance_type_name_ar']?.toString(),
      approximatePrice: json['approximate_price'] is int
          ? json['approximate_price'] as int
          : int.tryParse('${json['approximate_price']}'),
      compatibleCarModelIds: cc,
      serviceItemsDetail: items,
    );
  }
}

class FeedbackData {
  final int id;
  final String fullname;
  final String email;
  final String phoneNumber;
  final String feedbackSubject;
  final String feedbackDetails;
  final int carModel;

  FeedbackData({
    required this.id,
    required this.fullname,
    required this.email,
    required this.phoneNumber,
    required this.feedbackSubject,
    required this.feedbackDetails,
    required this.carModel,
  });

  factory FeedbackData.fromJson(Map<String, dynamic> json) {
    return FeedbackData(
      id: json['id'] ?? 0,
      fullname: json['fullname'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      feedbackSubject: json['feedback_subject'] ?? '',
      feedbackDetails: json['feedback_details'] ?? '',
      carModel: json['car_model'] ?? 0,
    );
  }
}
