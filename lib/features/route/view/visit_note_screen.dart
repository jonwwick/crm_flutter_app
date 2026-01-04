import 'package:flutter/material.dart';

class VisitNoteScreen extends StatefulWidget {
  final String? initialNote;
  const VisitNoteScreen({super.key, this.initialNote});

  @override
  State<VisitNoteScreen> createState() => _VisitNoteScreenState();
}

class _VisitNoteScreenState extends State<VisitNoteScreen> {
  late TextEditingController _controller;

  // Các tag ghi chú nhanh (Optional - Giống các app ghi chú)
  final List<String> _quickNotes = [
    'Khách hàng vắng mặt',
    'Khách hàng hẹn lại',
    'Đã tư vấn sản phẩm',
    'Giao hàng thành công',
    'Khách hàng phàn nàn',
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ghi chú', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context), // Đóng không lưu
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(
                context,
                _controller.text,
              ); // Trả về nội dung ghi chú
            },
            child: const Text(
              'Xong',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _controller,
                maxLines: null, // Cho phép xuống dòng thoải mái
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Nhập nội dung ghi chú...',
                  border: InputBorder.none,
                ),
                autofocus: true,
              ),
            ),
          ),

          // Thanh chọn nhanh (Optional)
          Container(
            height: 50,
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              itemCount: _quickNotes.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(_quickNotes[index]),
                    onPressed: () {
                      // Thêm text vào vị trí con trỏ
                      final text = _quickNotes[index];
                      final selection = _controller.selection;
                      final newText = _controller.text.replaceRange(
                        selection.start,
                        selection.end,
                        "$text ",
                      );
                      _controller.value = TextEditingValue(
                        text: newText,
                        selection: TextSelection.collapsed(
                          offset: selection.start + text.length + 1,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
