import 'package:crm_flutter_app/location/models/country_model.dart';
import 'package:crm_flutter_app/location/models/province_model.dart';
import 'package:crm_flutter_app/location/models/ward_model.dart';
import 'package:equatable/equatable.dart';

enum LocationStatus { initial, loading, loaded, error }

class LocationState extends Equatable {
  final LocationStatus status;
  final List<Country> countries;
  final List<Province> billingProvinces;
  final List<Ward> billingWards;
  final List<Province> shippingProvinces;
  final List<Ward> shippingWards;
  final List<Province> primaryProvinces;
  final List<Ward> primaryWards;
  final String? errorMessage;

  const LocationState({
    this.status = LocationStatus.initial,
    this.countries = const [],
    this.billingProvinces = const [],
    this.billingWards = const [],
    this.shippingProvinces = const [],
    this.shippingWards = const [],
    this.primaryProvinces = const [],
    this.primaryWards = const [],
    this.errorMessage,
  });

  LocationState copyWith({
    LocationStatus? status,
    List<Country>? countries,
    List<Province>? billingProvinces,
    List<Ward>? billingWards,
    List<Province>? shippingProvinces,
    List<Ward>? shippingWards,
    List<Province>? primaryProvinces,
    List<Ward>? primaryWards,
    String? errorMessage,
    bool clearProvinces = false, // Cờ để xóa dữ liệu cũ
    bool clearWards = false,
  }) {
    return LocationState(
      status: status ?? this.status,
      countries: countries ?? this.countries,
      billingProvinces:
          clearProvinces ? [] : billingProvinces ?? this.billingProvinces,
      billingWards: clearWards ? [] : billingWards ?? this.billingWards,
      shippingProvinces:
          clearProvinces ? [] : shippingProvinces ?? this.shippingProvinces,
      shippingWards: clearWards ? [] : shippingWards ?? this.shippingWards,
      primaryProvinces:
          clearProvinces ? [] : primaryProvinces ?? this.primaryProvinces,
      primaryWards: clearWards ? [] : primaryWards ?? this.primaryWards,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    countries,
    billingProvinces,
    billingWards,
    shippingProvinces,
    shippingWards,
    primaryProvinces,
    primaryWards,
    errorMessage,
  ];
}
