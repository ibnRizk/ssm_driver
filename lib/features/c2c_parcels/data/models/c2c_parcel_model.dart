import '../../../../core/utils/json_readers.dart';
import '../../domain/entities/c2c_parcel.dart';

/// The C2C item resource (C2C contract §3). Read leniently: the contract
/// shows one sample, and offers/mutation answers aren't specified.
class C2cParcelModel extends C2cParcel {
  const C2cParcelModel({
    required super.id,
    super.offerId,
    required super.reference,
    required super.status,
    required super.statusVersion,
    required super.isTerminal,
    required super.title,
    required super.description,
    required super.category,
    required super.weightKg,
    required super.isFragile,
    required super.pickupInstructions,
    required super.deliveryInstructions,
    required super.pickup,
    required super.dropoff,
    super.destinationArea,
    super.totalFee = '',
    super.currency = '',
    required super.nextActions,
    required super.requiresOtpToComplete,
    required super.expiresAt,
    super.offerActions,
  });

  /// With [coarse] — every offer, and anything still `driver_assigned` —
  /// the stops' names and phones and the parcel's instructions are dropped
  /// even if sent. Addresses, pins and address details are kept: the
  /// Driver sees them before accepting since 2026-11-16 (audit §3.4).
  ///
  /// The offer endpoint (API update 2026-10-20) returns a *flat* payload that
  /// carries `offer_id`, coarse coordinate objects (`pickup_area`,
  /// `dropoff_area`), and `destination_area`. That shape is detected here and
  /// routed to [_fromOfferJson] automatically.
  factory C2cParcelModel.fromJson(
    Map<String, dynamic> json, {
    bool coarse = false,
  }) {
    // ---- New flat offer payload (offer_id present) -------------------------
    if (json['offer_id'] != null) return C2cParcelModel._fromOfferJson(json);

    // ---- Legacy / full parcel payload -------------------------------------
    final C2cStatus? status = C2cStatus.fromApi(_string(json['status']));
    final bool hideDetails = coarse || status == C2cStatus.driverAssigned;
    final Map<String, dynamic> parcel = _map(json['parcel']);
    final dynamic requiresOtp = json['requires_otp_to_complete'];

    return C2cParcelModel(
      id: readInt(json['parcel_id'] ?? json['id']),
      reference: _string(json['reference']) ?? '',
      status: status,
      statusVersion: readInt(json['status_version']),
      isTerminal: json['is_terminal'] == true,
      title: _string(parcel['title']) ?? '',
      description: _string(parcel['description']) ?? '',
      category: _string(parcel['category']) ?? '',
      weightKg: parcel['weight_kg'] == null
          ? ''
          : readDecimal(parcel['weight_kg'], fallback: ''),
      isFragile: parcel['is_fragile'] == true,
      pickupInstructions: hideDetails
          ? ''
          : _string(parcel['pickup_instructions']) ?? '',
      deliveryInstructions: hideDetails
          ? ''
          : _string(parcel['delivery_instructions']) ?? '',
      pickup: _stop(
        json['pickup'] ?? json['sender'],
        coarse: hideDetails,
        flatArea: _areaOf(_prefixed(json, const <String>['pickup', 'sender'])),
      ),
      dropoff: _stop(
        json['dropoff'] ?? json['recipient'],
        coarse: hideDetails,
        flatArea: _areaOf(
          _prefixed(json, const <String>['dropoff', 'recipient', 'delivery']),
        ),
      ),
      nextActions: <C2cAction>[
        for (final dynamic a in _list(json['next_actions']))
          if (C2cAction.fromApi(_string(a)) case final C2cAction action) action,
      ],
      // The contract's completion carries the recipient's code (§5), so
      // only an explicit `false` skips it.
      requiresOtpToComplete: requiresOtp is! bool || requiresOtp,
      expiresAt: DateTime.tryParse(_string(json['expires_at']) ?? ''),
      offerActions: _offerActions(json['allowed_actions']),
    );
  }

  /// Parses the flat offer payload (API update 2026-10-20), plus the full
  /// `pickup` / `dropoff` objects added on 2026-11-16 (audit §3.4). Names
  /// and phones are never read here — they stay hidden until acceptance.
  ///
  /// ```json
  /// {
  ///   "offer_id": 72, "parcel_id": 501, "status": "dispatching",
  ///   "pickup":  { "address": "12 Tahrir St", "latitude": 30.0501,
  ///                "longitude": 31.2402,
  ///                "details": { "building": "12", "floor": "3",
  ///                             "apartment": "5" } },
  ///   "dropoff": { ... },
  ///   "pickup_area":  { "latitude": 30.05, "longitude": 31.24 },
  ///   "dropoff_area": { "latitude": 30.04, "longitude": 31.23 },
  ///   "destination_area": { "id": 10, "name": "Ramses",
  ///                         "display_name": "رمسيس" },
  ///   "total_fee": 25, "currency": "SAR",
  ///   "allowed_actions": ["accept", "reject"]
  /// }
  /// ```
  factory C2cParcelModel._fromOfferJson(Map<String, dynamic> json) {
    final Map<String, dynamic> pickupArea = _map(json['pickup_area']);
    final Map<String, dynamic> dropoffArea = _map(json['dropoff_area']);
    final Map<String, dynamic> destArea = _map(json['destination_area']);

    final C2cArea? destinationArea = destArea.isEmpty
        ? null
        : C2cArea(
            id: readInt(destArea['id']),
            name: _string(destArea['name']) ?? '',
            displayName: _string(destArea['display_name']) ?? '',
          );

    return C2cParcelModel(
      id: readInt(json['parcel_id']),
      offerId: readInt(json['offer_id']),
      reference: _string(json['reference']) ?? '',
      status: C2cStatus.fromApi(_string(json['status'])),
      // Offer payloads don't carry status_version or is_terminal.
      statusVersion: 0,
      isTerminal: false,
      title: '',
      description: '',
      category: '',
      weightKg: '',
      isFragile: false,
      pickupInstructions: '',
      deliveryInstructions: '',
      pickup: _offerStop(
        json['pickup'] ?? json['sender'],
        coordinates: pickupArea,
        area:
            _string(pickupArea['display_name']) ??
            _string(pickupArea['name']) ??
            _string(json['pickup_area_name']) ??
            '',
      ),
      dropoff: _offerStop(
        json['dropoff'] ?? json['recipient'],
        coordinates: dropoffArea,
        area: destinationArea?.label ?? '',
      ),
      destinationArea: destinationArea,
      totalFee: readDecimal(json['total_fee'], fallback: ''),
      currency: _string(json['currency']) ?? '',
      nextActions: const <C2cAction>[],
      // Offer payloads never include an OTP requirement.
      requiresOtpToComplete: false,
      expiresAt: DateTime.tryParse(_string(json['expires_at']) ?? ''),
      offerActions: _offerActions(json['allowed_actions']),
    );
  }

  /// One stop of the flat offer: the stop object's address, pin and
  /// details, falling back to the coarse [coordinates] and [area]. The
  /// object's own area wins over [area] only when [area] is empty.
  static C2cStop _offerStop(
    dynamic raw, {
    required Map<String, dynamic> coordinates,
    required String area,
  }) {
    final C2cStop stop = _stop(raw, coarse: true, flatArea: area);
    return C2cStop(
      name: '',
      phone: '',
      address: stop.address,
      area: area.isNotEmpty ? area : stop.area,
      latitude: stop.latitude ?? readDouble(coordinates['latitude']),
      longitude: stop.longitude ?? readDouble(coordinates['longitude']),
      building: stop.building,
      floor: stop.floor,
      apartment: stop.apartment,
      addressNote: stop.addressNote,
    );
  }

  /// [flatArea] is the area read from the item's own `pickup_*` /
  /// `dropoff_*` fields, used when the stop object carries none. With
  /// [coarse] the name and phone are dropped.
  static C2cStop _stop(
    dynamic raw, {
    required bool coarse,
    required String flatArea,
  }) {
    final Map<String, dynamic> json = _map(raw);
    final dynamic address = json['address'];
    final Map<String, dynamic> addressMap = _map(address);
    final String ownArea = _areaOf(json);
    final String area = ownArea.isNotEmpty
        ? ownArea
        // e.g. `"address": {"district": …, "city": …}`.
        : _areaOf(addressMap).isNotEmpty
        ? _areaOf(addressMap)
        : flatArea;
    final _AddressDetails details = _AddressDetails.of(json, addressMap);

    return C2cStop(
      name: coarse ? '' : _string(json['name']) ?? '',
      phone: coarse ? '' : _string(json['phone']) ?? '',
      address:
          _string(address) ??
          _firstText(addressMap, _streetKeys) ??
          _firstText(json, const <String>[
            'full_address',
            'formatted_address',
          ]) ??
          '',
      area: area,
      latitude: readDouble(json['latitude'] ?? addressMap['latitude']),
      longitude: readDouble(json['longitude'] ?? addressMap['longitude']),
      building: details.building,
      floor: details.floor,
      apartment: details.apartment,
      addressNote: details.note,
    );
  }

  /// `allowed_actions`, keeping the ones this app knows. Missing, empty or
  /// all-unknown means the default — accept and reject.
  static Set<C2cOfferAction> _offerActions(dynamic raw) {
    final Set<C2cOfferAction> actions = <C2cOfferAction>{
      for (final dynamic a in _list(raw))
        if (C2cOfferAction.fromApi(_string(a)) case final C2cOfferAction action)
          action,
    };
    return actions.isEmpty
        ? const <C2cOfferAction>{C2cOfferAction.accept, C2cOfferAction.reject}
        : actions;
  }

  /// Where an address object keeps its street line.
  static const List<String> _streetKeys = <String>[
    'address',
    'full_address',
    'formatted_address',
    'street',
  ];

  /// Fields that already name the whole coarse area ("Al Malaz, Riyadh").
  static const List<String> _areaKeys = <String>[
    'area',
    'approximate_area',
    'area_name',
    'region',
  ];
  static const List<String> _districtKeys = <String>[
    'district',
    'district_name',
    'neighborhood',
    'neighbourhood',
    'zone',
    'zone_name',
  ];
  static const List<String> _cityKeys = <String>[
    'city',
    'city_name',
    'governorate',
  ];

  /// The coarse area from whichever of these fields [json] carries: a
  /// whole-area field, else "district, city".
  static String _areaOf(Map<String, dynamic> json) {
    final String? area = _firstName(json, _areaKeys);
    if (area != null) return area;
    final String? district = _firstName(json, _districtKeys);
    final String? city = _firstName(json, _cityKeys);
    return <String>{?district, ?city}.join(', ');
  }

  /// The first of [keys] holding a name: a string, or an object with one
  /// (`{"id": 3, "name": "Talkha"}`).
  static String? _firstName(Map<String, dynamic> json, List<String> keys) {
    for (final String key in keys) {
      final dynamic value = json[key];
      final String? name = value is Map<String, dynamic>
          ? _string(value['name']) ?? _string(value['title'])
          : _string(value);
      if (name != null) return name.trim();
    }
    return null;
  }

  /// The item's flat `<prefix>_<field>` entries ("pickup_area",
  /// "sender_city"), keyed by `<field>`. The first prefix wins.
  static Map<String, dynamic> _prefixed(
    Map<String, dynamic> json,
    List<String> prefixes,
  ) => <String, dynamic>{
    for (final String prefix in prefixes.reversed)
      for (final MapEntry<String, dynamic> e in json.entries)
        if (e.key.startsWith('${prefix}_'))
          e.key.substring(prefix.length + 1): e.value,
  };
}

/// Building / floor / apartment and a free-text note, read from a stop's
/// `details` (object or text), its `address` object, or the stop itself.
class _AddressDetails {
  final String building;
  final String floor;
  final String apartment;
  final String note;

  const _AddressDetails(this.building, this.floor, this.apartment, this.note);

  static const List<String> _buildingKeys = <String>[
    'building',
    'building_number',
    'building_no',
    'house',
    'house_number',
  ];
  static const List<String> _floorKeys = <String>['floor', 'floor_number'];
  static const List<String> _apartmentKeys = <String>[
    'apartment',
    'apartment_number',
    'apartment_no',
    'flat',
    'unit',
  ];
  static const List<String> _noteKeys = <String>[
    'note',
    'notes',
    'landmark',
    'additional_info',
  ];

  factory _AddressDetails.of(
    Map<String, dynamic> stop,
    Map<String, dynamic> address,
  ) {
    final dynamic raw = stop['details'] ?? stop['address_details'];
    final List<Map<String, dynamic>> sources = <Map<String, dynamic>>[
      _map(raw),
      address,
      stop,
    ];
    String pick(List<String> keys) {
      for (final Map<String, dynamic> source in sources) {
        final String? value = _firstText(source, keys);
        if (value != null) return value;
      }
      return '';
    }

    return _AddressDetails(
      pick(_buildingKeys),
      pick(_floorKeys),
      pick(_apartmentKeys),
      _string(raw)?.trim() ?? pick(_noteKeys),
    );
  }
}

/// The first of [keys] holding text or a number, trimmed.
String? _firstText(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value is num) return '$value';
    final String? text = _string(value);
    if (text != null) return text.trim();
  }
  return null;
}

String? _string(dynamic value) =>
    value is String && value.trim().isNotEmpty ? value : null;

Map<String, dynamic> _map(dynamic value) =>
    value is Map<String, dynamic> ? value : const <String, dynamic>{};

List<dynamic> _list(dynamic value) => value is List ? value : const <dynamic>[];
