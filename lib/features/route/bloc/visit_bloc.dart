import 'package:crm_flutter_app/features/route/bloc/visit_event.dart';
import 'package:crm_flutter_app/features/route/bloc/visit_state.dart';
import 'package:crm_flutter_app/features/route/repository/visit_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VisitBloc extends Bloc<VisitEvent, VisitState> {
  final VisitRepository visitRepository;

  VisitBloc({required this.visitRepository}) : super(VisitInitial()) {
    on<FetchVisitedList>((event, emit) async {
      emit(VisitedListLoading());
      try {
        final visits = await visitRepository.getVisitedList(
          date: event.date,
          userId: event.userId,
        );
        emit(VisitedListLoaded(visits: visits, date: event.date));
      } catch (e) {
        emit(VisitedListFailure(e.toString()));
      }
    });

    on<VisitCheckInEvent>((event, emit) async {
      emit(VisitLoading());
      try {
        final visitId = await visitRepository.checkIn(
          customerId: event.customerId,
          latitude: event.latitude,
          longitude: event.longitude,
          batteryLevel: event.batteryLevel,
          distance: event.distance,
        );
        emit(VisitCheckInSuccess(visitId));
      } catch (e) {
        emit(VisitFailure(e.toString()));
      }
    });

    on<VisitCheckOutEvent>((event, emit) async {
      emit(VisitLoading());
      try {
        await visitRepository.checkOut(
          visitId: event.visitId,
          latitude: event.latitude,
          longitude: event.longitude,
          note: event.note,
          visitType: event.visitType,
          isShopOpen: event.isShopOpen,
          imagePaths: event.imagePaths,
          inventories: event.inventories,
        );
        emit(VisitCheckOutSuccess());
      } catch (e) {
        emit(VisitFailure(e.toString()));
      }
    });
  }
}
