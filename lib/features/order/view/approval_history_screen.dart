import 'package:crm_flutter_app/features/order/model/approval_history_model.dart';
import 'package:crm_flutter_app/features/order/repository/order_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ApprovalHistoryScreen extends StatefulWidget {
  final int orderId;

  const ApprovalHistoryScreen({super.key, required this.orderId});

  @override
  State<ApprovalHistoryScreen> createState() => _ApprovalHistoryScreenState();
}

class _ApprovalHistoryScreenState extends State<ApprovalHistoryScreen> {
  late Future<List<ApprovalHistoryItem>> _historyFuture;

  @override
  void initState() {
    super.initState();
    // Gọi repository từ context
    _historyFuture = RepositoryProvider.of<OrderRepository>(
      context,
    ).getApprovalHistory(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Lịch sử phê duyệt",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<List<ApprovalHistoryItem>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Lỗi: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Chưa có lịch sử phê duyệt"));
          }

          final list = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, index) {
              // Vẽ đường nối dọc (Timeline effect)
              return Container(
                margin: const EdgeInsets.only(left: 20), // Căn theo avatar
                height: 20,
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(color: Colors.grey, width: 1),
                  ),
                ),
              );
            },
            itemBuilder: (context, index) {
              final item = list[index];
              return _buildHistoryItem(item);
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryItem(ApprovalHistoryItem item) {
    final formatter = DateFormat('dd/MM/yyyy HH:mm');

    // Màu sắc badge trạng thái
    Color badgeColor = Colors.blue.shade50;
    Color textColor = Colors.blue;
    String statusText = item.action;

    if (item.action == 'Phê duyệt' || item.action == 'Approved') {
      badgeColor = Colors.green.shade50;
      textColor = Colors.green;
      statusText = 'Đã duyệt';
    } else if (item.action == 'Từ chối' || item.action == 'Rejected') {
      badgeColor = Colors.red.shade50;
      textColor = Colors.red;
      statusText = 'Đã từ chối';
    } else if (item.action == 'Gửi yêu cầu') {
      statusText = 'Người gửi';
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar
        CircleAvatar(
          radius: 20,
          backgroundColor: Colors.grey[200],
          child: Text(
            item.user?.name.isNotEmpty == true
                ? item.user!.name[0].toUpperCase()
                : 'U',
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Nội dung
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tên + Chức vụ/Role
              RichText(
                text: TextSpan(
                  text: item.user?.name ?? 'Unknown',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  children: [
                    if (item.user?.role != null)
                      TextSpan(
                        text: ' (${item.user!.role})',
                        style: const TextStyle(
                          fontWeight: FontWeight.normal,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),

              // Thời gian (Có icon mũi tên nếu là người gửi)
              Row(
                children: [
                  if (item.action == 'Gửi yêu cầu')
                    const Icon(
                      Icons.arrow_forward,
                      size: 14,
                      color: Colors.blue,
                    )
                  else
                    const Icon(
                      Icons.check_circle,
                      size: 14,
                      color: Colors.green,
                    ),
                  const SizedBox(width: 4),
                  Text(
                    formatter.format(item.createdAt),
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),

              // Ghi chú (nếu có)
              if (item.note != null && item.note!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    "Ghi chú: ${item.note}",
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.black54,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Badge trạng thái bên phải
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            statusText,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
