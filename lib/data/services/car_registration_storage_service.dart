import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:volvo/firebase_options.dart';

/// Uploads vehicle/driver documents to Firebase Storage under `user_documents/{userId}/`.
class CarRegistrationStorageService {
  /// [documentType] is a short slug, e.g. `car_reg_front`, `driver_license_back`.
  Future<String?> uploadDocument({
    required File file,
    required int userId,
    required String documentType,
  }) async {
    if (!kFirebaseStorageEnabled) {
      return null;
    }
    final ref = FirebaseStorage.instance
        .ref()
        .child('user_documents')
        .child('$userId')
        .child('${documentType}_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ref.putFile(file);
    return ref.getDownloadURL();
  }
}
