import '../core/database/tables/address_table.dart';

class AddressModel {
  final int? id;
  final int personId;
  final String address;
  final String? rt;
  final String? rw;
  final String? city;
  final String? province;
  final String? postalCode;
  final String? country;
  final bool isCurrent;

  const AddressModel({
    this.id,
    required this.personId,
    required this.address,
    this.rt,
    this.rw,
    this.city,
    this.province,
    this.postalCode,
    this.country,
    this.isCurrent = false,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    final rawCurrent = map[AddressTable.colIsCurrent];
    final bool current = rawCurrent is bool
        ? rawCurrent
        : rawCurrent is int
            ? rawCurrent == 1
            : false;

    return AddressModel(
      id: map[AddressTable.colId] as int?,
      personId: (map[AddressTable.colPersonId] as int?) ?? 0,
      address: (map[AddressTable.colAddress] as String?) ?? '',
      rt: map[AddressTable.colRt] as String?,
      rw: map[AddressTable.colRw] as String?,
      city: map[AddressTable.colCity] as String?,
      province: map[AddressTable.colProvince] as String?,
      postalCode: map[AddressTable.colPostalCode] as String?,
      country: map[AddressTable.colCountry] as String?,
      isCurrent: current,
    );
  }

  Map<String, dynamic> toMap({bool includeId = false}) {
    return {
      if (includeId && id != null) AddressTable.colId: id,
      AddressTable.colPersonId: personId,
      AddressTable.colAddress: address,
      AddressTable.colRt: rt,
      AddressTable.colRw: rw,
      AddressTable.colCity: city,
      AddressTable.colProvince: province,
      AddressTable.colPostalCode: postalCode,
      AddressTable.colCountry: country,
      AddressTable.colIsCurrent: isCurrent ? 1 : 0,
    };
  }
}
