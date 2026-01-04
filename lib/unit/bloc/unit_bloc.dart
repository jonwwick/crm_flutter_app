import 'package:crm_flutter_app/unit/bloc/unit_event.dart';
import 'package:crm_flutter_app/unit/bloc/unit_state.dart';
import 'package:crm_flutter_app/unit/repository/unit_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UnitBloc extends Bloc<UnitEvent, UnitState> {
  final UnitRepository repository;

  UnitBloc({required this.repository}) : super(UnitLoading()) {
    on<LoadUnits>((event, emit) async {
      emit(UnitLoading());
      try {
        final units = await repository.fetchAllUnits();
        emit(UnitListLoaded(units));
      } catch (e) {
        emit(UnitError(e.toString()));
      }
    });

    on<SelectUnit>((event, emit) async {
      if (state is UnitListLoaded) {
        final currentUnits = (state as UnitListLoaded).units;
        try {
          // Load chi tiết để lấy danh sách thành viên mới nhất
          final detail = await repository.fetchUnitDetail(event.id);
          emit(UnitListLoaded(currentUnits, selectedUnit: detail));
        } catch (e) {
          // Nếu lỗi thì giữ nguyên list, ko select
          emit(UnitListLoaded(currentUnits));
        }
      }
    });

    on<CreateUnitEvent>((event, emit) async {
      try {
        await repository.createUnit(event.name, event.code);
        add(LoadUnits()); // Reload lại list sau khi tạo
      } catch (e) {
        emit(UnitError(e.toString()));
      }
    });

    on<AddMemberEvent>((event, emit) async {
      try {
        await repository.addMember(event.unitId, event.userId);
        // Reload lại chi tiết unit đang chọn
        add(SelectUnit(event.unitId));
      } catch (e) {
        emit(UnitError("Không thể thêm thành viên: $e"));
      }
    });

    on<SetTargetEvent>((event, emit) async {
      try {
        await repository.setTarget(
          event.unitId,
          event.month,
          event.year,
          event.amount,
        );
        // Sau khi đặt xong, có thể reload lại unit (nếu bạn muốn hiển thị KPI vừa đặt)
        add(SelectUnit(event.unitId));
        // Tạm thời chỉ thông báo thành công qua UI (nếu cần)
      } catch (e) {
        emit(UnitError("Lỗi đặt KPI: $e"));
      }
    });

    on<LoadUnitTargetsEvent>((event, emit) async {
      emit(UnitLoading());
      try {
        final targets = await repository.fetchUnitTargets(
          event.month,
          event.year,
        );
        emit(UnitTargetsLoaded(targets, event.month, event.year));
      } catch (e) {
        emit(UnitError(e.toString()));
      }
    });

    on<SaveBatchTargetsEvent>((event, emit) async {
      try {
        await repository.saveBatchTargets(
          unitId: event.unitId,
          month: event.month,
          year: event.year,
          monthAmount: event.monthAmount,
          quarterAmount: event.quarterAmount,
          yearAmount: event.yearAmount,
        );
        // Reload lại bảng sau khi lưu xong
        add(LoadUnitTargetsEvent(event.month, event.year));
      } catch (e) {
        emit(UnitError("Lỗi lưu KPI: $e"));
      }
    });

    on<LoadMemberTargetsEvent>((event, emit) async {
      // 1. QUAN TRỌNG: Emit trạng thái Loading để UI biết mà hiển thị vòng quay
      emit(UnitLoading());

      try {
        final members = await repository.fetchMemberTargets(
          event.unitId,
          event.month,
          event.year,
        );

        // Debug: In ra log xem có chạy vào đây không
        print(
          "Bloc Loaded: Tháng ${event.month} - ${members.length} nhân viên",
        );

        emit(
          MemberTargetsLoaded(
            members: members,
            unitId: event.unitId,
            month: event.month,
            year: event.year,
          ),
        );
      } catch (e) {
        print("Bloc Error: $e"); // In lỗi ra xem
        emit(UnitError("Lỗi tải KPI nhân viên: $e"));
      }
    });

    // Xử lý sự kiện Lưu KPI Nhân viên
    on<SaveMemberTargetEvent>((event, emit) async {
      try {
        await repository.saveMemberTarget(
          unitId: event.unitId,
          userId: event.userId,
          month: event.month,
          year: event.year,
          monthAmount: event.monthAmount,
          quarterAmount: event.quarterAmount,
          yearAmount: event.yearAmount,
        );

        // Sau khi lưu xong, load lại danh sách để cập nhật số mới
        add(LoadMemberTargetsEvent(event.unitId, event.month, event.year));
      } catch (e) {
        emit(UnitError("Lỗi lưu KPI nhân viên: $e"));
      }
    });

    on<LoadYearlyStatsEvent>((event, emit) async {
      // emit(UnitLoading()); // Có thể bật loading nếu muốn
      try {
        final stats = await repository.fetchYearlyStats(
          event.unitId,
          event.year,
        );
        emit(YearlyStatsLoaded(stats, event.year));
      } catch (e) {
        emit(UnitError("Lỗi tải biểu đồ: $e"));
      }
    });
  }
}
