import 'package:flutter_bloc/flutter_bloc.dart';

enum UiMode { full, shipper, sale }

class UiModeCubit extends Cubit<UiMode> {
  UiModeCubit() : super(UiMode.full); // Mặc định là Full

  void switchToFull() => emit(UiMode.full);
  void switchToShipper() => emit(UiMode.shipper);
  void switchToSale() => emit(UiMode.sale);
}
