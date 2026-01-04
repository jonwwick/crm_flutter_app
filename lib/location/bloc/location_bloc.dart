import 'package:crm_flutter_app/location/bloc/location_event.dart';
import 'package:crm_flutter_app/location/bloc/location_state.dart';
import 'package:crm_flutter_app/location/repositories/location_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final LocationRepository locationRepository;

  LocationBloc({required this.locationRepository})
    : super(const LocationState()) {
    on<FetchCountries>(_onFetchCountries);
    on<FetchProvinces>(_onFetchProince);
    on<FetchWards>(_onFetchWard);
  }

  Future<void> _onFetchCountries(
    FetchCountries event,
    Emitter<LocationState> emit,
  ) async {
    emit(state.copyWith(status: LocationStatus.loading));
    try {
      final countries = await locationRepository.fetchCountries();
      emit(
        state.copyWith(
          status: LocationStatus.loaded,
          countries: countries,
          clearProvinces: true,
          clearWards: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: LocationStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onFetchProince(
    FetchProvinces event,
    Emitter<LocationState> emit,
  ) async {
    emit(state.copyWith(status: LocationStatus.loading, clearWards: true));
    try {
      final province = await locationRepository.fetchProvinces(event.countryId);
      if (event.type == AddressType.billing) {
        emit(
          state.copyWith(
            status: LocationStatus.loaded,
            billingProvinces: province,
          ),
        );
      } else if (event.type == AddressType.primary) {
        emit(
          state.copyWith(
            status: LocationStatus.loaded,
            primaryProvinces: province,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: LocationStatus.loaded,
            shippingProvinces: province,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: LocationStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onFetchWard(
    FetchWards event,
    Emitter<LocationState> emit,
  ) async {
    emit(state.copyWith(status: LocationStatus.loading));
    try {
      final ward = await locationRepository.fetchWards(event.provinceId);
      if (event.type == AddressType.billing) {
        emit(state.copyWith(status: LocationStatus.loaded, billingWards: ward));
      } else if (event.type == AddressType.primary) {
        emit(state.copyWith(status: LocationStatus.loaded, primaryWards: ward));
      } else {
        emit(
          state.copyWith(status: LocationStatus.loaded, shippingWards: ward),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: LocationStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
