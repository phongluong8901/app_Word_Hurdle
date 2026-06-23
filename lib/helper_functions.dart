import 'package:flutter/material.dart';

// Hàm nhanh hiển thị một thanh thông báo nhỏ (SnackBar) dưới đáy màn hình
void showMsg(BuildContext context, String msg) =>
    ScaffoldMessenger
        .of(context)  // 1. .of(context): Cầm bản đồ vị trí 'context', chạy ngược lên trên để tìm ông trùm ScaffoldMessenger gần nhất.

        .showSnackBar(SnackBar(content: Text(msg))); // Hiển thị dòng nội dung chữ 'msg'

// Hàm hiển thị một hộp thoại thông báo (Dialog) chặn giữa màn hình khi Thắng hoặc Thua
void showResult({
  required BuildContext context,     // Ngữ cảnh để biết hiển thị ở màn hình nào
  required String title,             // Tiêu đề của hộp thoại (Ví dụ: 'You Win!!!')
  required String body,              // Nội dung hộp thoại (Ví dụ: 'The word was APPLE')
  required VoidCallback onPlayAgain, // Sự kiện chạy khi bấm nút PLAY AGAIN
  required VoidCallback onCancel,    // Sự kiện chạy khi bấm nút QUIT
}) {
  // Hàm của Flutter để kích hoạt mở một Dialog lên màn hình
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),     // Vẽ tiêu đề hộp thoại
      content: Text(body),    // Vẽ nội dung thông báo từ khóa
      actions: [
        // Nút bấm số 1: Thoát ván chơi
        TextButton(
          onPressed: onCancel,
          child: const Text('QUIT'),
        ),
        // Nút bấm số 2: Tái khởi động ván mới
        TextButton(
          onPressed: onPlayAgain,
          child: const Text('PLAY AGAIN'),
        ),
      ],
    ),
  );
}

// ======================================================================
// BẢN GIẢI THÍCH CHI TIẾT SÂU - FILE HELPER_FUNTIONS.DART
// ======================================================================
//
// --- PHẦN 1: HÀM HIỂN THỊ THÔNG BÁO NHANH (SHOWMSG) ---
//
// 1. Bản chất và Logic hoạt động:
// - Hàm showMsg sử dụng toán tử rút gọn '=>' (Fat Arrow) vì nó chỉ thực hiện đúng một câu lệnh duy nhất là hiển thị SnackBar.
// - 'ScaffoldMessenger.of(context)': Đây là trình quản lý thông báo toàn cục của Flutter. Nó có nhiệm vụ tìm kiếm widget Scaffold gần nhất trong cây thư mục giao diện để làm điểm tựa và bắn một thanh thông báo lên.
// - 'SnackBar': Là một thanh thông báo nhỏ màu xám đen mặc định, tự động trồi lên từ đáy màn hình điện thoại và tự ẩn đi sau vài giây. Trong dự án này, nó được dùng để cảnh báo người chơi khi họ gõ một từ không có nghĩa (Ví dụ: 'Not a word in my dictionary').
//
//
// --- PHẦN 2: HÀM HIỂN THỊ HỘP THOẠI KẾT QUẢ (SHOWRESULT) ---
//
// 1. Ý nghĩa của các tham số đầu vào (Named Parameters):
// - Hàm này sử dụng cặp ngoặc nhọn {} để truyền tham số theo tên, giúp lúc gọi hàm ở file màn hình chính không bị nhầm lẫn thứ tự.
// - Tất cả các tham số đều có từ khóa 'required' phía trước, bắt buộc nơi gọi phải truyền đầy đủ thông tin: Tiêu đề (title), Nội dung (body) và 2 hàm thực thi hành động (onPlayAgain, onCancel).
// - 'VoidCallback': Đây là một kiểu dữ liệu đặc biệt trong Dart đại diện cho một "Hàm không có tham số đầu vào và không trả về dữ liệu" (Ví dụ: cấu trúc anonymous function () {} ).
//
// 2. Logic dựng cấu trúc Hộp thoại (showDialog & AlertDialog):
// - 'showDialog': Đây là hàm có sẵn do thư viện Material của Flutter cung cấp. Khi được gọi, nó sẽ làm mờ toàn bộ màn hình nền phía sau của game và hiển thị một layer mới đè lên chính giữa để thu hút sự tập trung của người dùng.
// - 'AlertDialog': Là một Widget được thiết kế sẵn theo chuẩn giao diện của Google. Nó tự động chia bố cục hộp thoại thành 3 phần rõ rệt:
// + title: Nằm trên cùng, dùng để ghi trạng thái thắng hay thua bằng cỡ chữ lớn.
// + content: Nằm ở giữa, dùng để thông báo cho người chơi biết đáp án chính xác của từ khóa bí mật ván đó là gì.
// + actions: Nhận vào một mảng danh sách các Widget (thường là các nút bấm TextButton) xếp hàng ngang ở góc dưới cùng bên phải.
// - Khi người dùng tương tác bấm vào một trong hai nút QUIT hoặc PLAY AGAIN, hệ thống sẽ kích hoạt hàm Callback tương ứng được truyền từ màn hình WordHurdlePage xuống để điều hướng đóng hộp thoại (Navigator.pop) hoặc làm sạch bàn cờ (provider.reset) ngay lập tức.
// ======================================================================