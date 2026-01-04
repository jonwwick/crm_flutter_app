import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_bloc.dart';
import 'package:crm_flutter_app/auth/bloc/auth_state.dart';

class WriteAccessOnly extends StatelessWidget {
  final Widget child;
  final bool
  hideCompletely; // True: Ẩn luôn (cho FAB), False: Hiện nhưng không bấm được (cho Shortcut)

  const WriteAccessOnly({
    super.key,
    required this.child,
    this.hideCompletely = true,
  });

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    bool canWrite = true;

    if (authState is AuthSuccess && authState.user != null) {
      // Nếu là shipper -> Không được ghi (false)
      if (authState.user!.role?.toLowerCase() == 'shipper') {
        canWrite = false;
      }
    }

    // Nếu có quyền ghi -> Hiển thị bình thường
    if (canWrite) {
      return child;
    }

    // Nếu KHÔNG có quyền ghi:
    if (hideCompletely) {
      return const SizedBox.shrink(); // Ẩn hoàn toàn (Dùng cho nút Save, nút +)
    } else {
      // Làm mờ và chặn sự kiện click (Dùng cho các nút trên Dashboard)
      return Opacity(
        opacity: 0.5,
        child: AbsorbPointer(
          absorbing: true, // Chặn mọi cú click vào child
          child: child,
        ),
      );
    }
  }
}
