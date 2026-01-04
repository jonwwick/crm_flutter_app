import 'package:equatable/equatable.dart';

enum AddressType { billing, shipping, primary }

abstract class LocationEvent extends Equatable {
  const LocationEvent();
  @override
  List<Object> get props => [];
}

class FetchCountries extends LocationEvent {}

class FetchProvinces extends LocationEvent {
  final int countryId;
  final AddressType type;
  const FetchProvinces(this.countryId, this.type);
  @override
  List<Object> get props => [countryId, type];
}

class FetchWards extends LocationEvent {
  final int provinceId;
  final AddressType type;
  const FetchWards(this.provinceId, this.type);
  @override
  List<Object> get props => [provinceId, type];
}
