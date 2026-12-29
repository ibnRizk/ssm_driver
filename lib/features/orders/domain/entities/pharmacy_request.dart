import 'package:equatable/equatable.dart';

/// What the customer asked for on a pharmacy order. The pharmacy is not a
/// merchant: the Driver buys the items there, then collects their price (per
/// the pharmacy's invoice) from the customer on top of the delivery fee.
class PharmacyRequest extends Equatable {
  final int id;

  /// The customer's own words; empty when they only sent a prescription.
  final String requestText;

  /// Empty when the customer named none — any nearby pharmacy will do.
  final String pharmacyName;

  final bool hasPrescription;

  const PharmacyRequest({
    required this.id,
    required this.requestText,
    required this.pharmacyName,
    required this.hasPrescription,
  });

  @override
  List<Object?> get props => [id, requestText, pharmacyName, hasPrescription];
}
