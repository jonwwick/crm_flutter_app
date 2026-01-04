import 'dart:io';

import 'package:crm_flutter_app/features/lead/bloc/ead_event.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_bloc.dart';
import 'package:crm_flutter_app/features/lead/bloc/lead_state.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LeadImportPreviewScreen extends StatelessWidget {
  final File fileToImport;
  final List<dynamic> previewData;

  const LeadImportPreviewScreen({
    super.key,
    required this.fileToImport,
    required this.previewData,
  });

  Color _getStatusColor(String status) {
    switch (status) {
      case 'duplicate':
        return Colors.orange.shade100;
      case 'invalid':
        return Colors.red.shade100;
      case 'new':
      default:
        return Colors.white;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'duplicate':
        return Icons.copy_all_outlined;
      case 'invalid':
        return Icons.error_outline;
      case 'new':
      default:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ivalidCount =
        previewData.where((item) => item['status'] == 'invalid').length;
    final duplicateCount =
        previewData.where((item) => item['status'] == 'duplicate').length;
    final newCount =
        previewData.where((item) => item['status'] == 'new').length;

    return Scaffold(
      appBar: AppBar(title: const Text('Xem trước Import KH tiềm năng')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Đã phân tích 50 dòng đầu tiên'),
                const SizedBox(height: 8),
                Text(
                  '• Hợp lệ (mới): $newCount',
                  style: const TextStyle(color: Colors.green),
                ),
                Text(
                  '• Trùng lặp: $duplicateCount',
                  style: const TextStyle(color: Colors.orange),
                ),
                Text(
                  '• Lỗi cú pháp: $ivalidCount',
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
          ),
          const Divider(),

          Expanded(
            child: ListView.builder(
              itemCount: previewData.length,
              itemBuilder: (context, index) {
                final item = previewData[index];
                if (item == null || item is! Map<String, dynamic>) {
                  // Xử lý trường hợp không mong muốn khi item là null
                  return const ListTile(title: Text('Dòng dữ liệu lỗi (null)'));
                }
                final status =
                    item['status']?.toString() ??
                    'unknown'; // Dùng ?.toString() và giá trị mặc định
                final reason =
                    item['reason']?.toString() ??
                    ''; // Dùng ?.toString() và giá trị mặc định là chuỗi rỗng
                final rowNum = item['row']?.toString() ?? '?';

                String title = 'Không có dữ liệu';
                String subtitle = 'Không có thông tin liên hệ';

                if (item['data'] != null &&
                    item['data'] is Map<String, dynamic>) {
                  final data = item['data'] as Map<String, dynamic>;

                  // Lấy title và subtitle từ 'data', đảm bảo chúng là String
                  final tempTitle = data['Họ và tên'] ?? data['Full Name'];
                  final tempSubtitle =
                      data['Email cơ quan'] ??
                      data['Email'] ??
                      data['ĐT di động'];

                  // Chỉ ghi đè nếu tìm thấy dữ liệu
                  if (tempTitle != null && tempTitle.toString().isNotEmpty) {
                    title = tempTitle.toString();
                  }
                  if (tempSubtitle != null &&
                      tempSubtitle.toString().isNotEmpty) {
                    subtitle = tempSubtitle.toString();
                  }
                }

                return Container(
                  color: _getStatusColor(status),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey[300],
                      child: Text(rowNum),
                    ),
                    title: Text(title.toString()),
                    subtitle: Text(subtitle.toString()),
                    trailing: Icon(
                      _getStatusIcon(status),
                      color:
                          status == 'invalid'
                              ? Colors.red
                              : (status == 'duplicate'
                                  ? Colors.orange
                                  : Colors.green),
                    ),
                    onTap:
                        (status != 'new' && reason.isNotEmpty)
                            ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Lý do (Dòng $rowNum): $reason',
                                  ),
                                ),
                              );
                            }
                            : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: BlocListener<LeadBloc, LeadState>(
            listener: (context, state) {
              final navigator = Navigator.of(context);
              if (state is LeadImportLoading) {
                print('🔄 [Preview] Hiện loading dialog...');

                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder:
                      (context) => const Dialog(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text('Đang import toàn bộ file...'),
                            ],
                          ),
                        ),
                      ),
                );
              } else if (state is LeadImportSuccess) {
                if (navigator.canPop()) {
                  navigator.pop();
                }
                // Bước 2: Đóng màn hình Preview và trả về `true`
                navigator.pop(true);
              } else if (state is LeadImportFailure) {
                print('❌ [Preview] Import thất bại: ${state.message}');

                final navigator = Navigator.of(context);
                if (navigator.canPop()) {
                  navigator.pop(); // Đóng dialog loading
                  print('✅ [Preview] Đã đóng loading dialog');
                }
                final hasSuccessfulImports = (state.successCount ?? 0) > 0;

                showDialog(
                  context: context,
                  builder:
                      (dialogContext) => AlertDialog(
                        title: Text(
                          hasSuccessfulImports
                              ? 'Import hoàn tất (có lỗi)'
                              : 'Import thất bại',
                        ),
                        content: SingleChildScrollView(
                          child: Text(
                            hasSuccessfulImports
                                ? '✅ Đã import thành công ${state.successCount} KH tiềm năng\n\n'
                                    '❌ Có ${state.errors?.length ?? 0} lỗi:\n'
                                    '${state.errors?.map((e) => 'Dòng ${e['row']}: ${e['message']}').join('\n') ?? ''}'
                                : '❌ ${state.message}\n\n'
                                    '${state.errors?.map((e) => 'Dòng ${e['row']}: ${e['message']}').join('\n') ?? ''}',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              // Nếu có dòng thành công, trả về true để refresh list
                              final result =
                                  hasSuccessfulImports ? true : false;

                              // Bước 1: Đóng dialog error
                              Navigator.of(dialogContext).pop();
                              print('✅ [Preview] Đã đóng dialog error');

                              // Bước 2: Đóng màn hình preview
                              Navigator.of(context).pop(result);
                              print(
                                '🔙 [Preview] Đóng màn hình preview với result=$result',
                              );
                            },
                            child: const Text('Đóng'),
                          ),
                        ],
                      ),
                );
              }
            },
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed:
                  newCount > 0
                      ? () {
                        print('🔵 [Preview] Bấm nút Import');

                        context.read<LeadBloc>().add(
                          ConfirmImportLeads(fileToImport),
                        );
                      }
                      : null,
              child: Text(
                newCount > 0
                    ? 'Xác nhận Import ($newCount dòng mới)'
                    : 'Không có dòng hợp lệ',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
