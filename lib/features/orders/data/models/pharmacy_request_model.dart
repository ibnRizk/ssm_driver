import '../../../../core/utils/json_readers.dart';
import '../../domain/entities/pharmacy_request.dart';

class PharmacyRequestModel extends PharmacyRequest {
  const PharmacyRequestModel({
    required super.id,
    required super.requestText,
    required super.pharmacyName,
    required super.hasPrescription,
  });

  /// `null` for an ordinary order, where the API sends
  /// `"pharmacy_request": null` (or, on older servers, nothing).
  ///
  /// `prescription_url` isn't kept: the image is fetched from the same
  /// documented endpoint by order id, so the Driver's token only ever goes
  /// to the configured API host.
  static PharmacyRequestModel? tryParse(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    return PharmacyRequestModel(
      id: readInt(json['id']),
      requestText: _text(json['request_text']),
      pharmacyName: _text(json['pharmacy_name']),
      hasPrescription: json['has_prescription'] == true,
    );
  }

  static String _text(dynamic value) => value is String ? value.trim() : '';
}
