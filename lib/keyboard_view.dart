import 'package:flutter/material.dart';
// Mảng 2 chiều chứa các ký tự theo chuẩn bàn phím QWERTY
const keysList = [
  [
    'Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P',
  ],
  [
    'A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L',
  ],
  [
    'Z', 'X', 'C', 'V', 'B', 'N', 'M',
  ],
];

//--- PHẦN 2: LỚP BÀN PHÍM CHÍNH (KEYBOARDVIEW) ---
class KeyboardView extends StatelessWidget {
  final List<String> excludedLetters; // Danh sách chữ đoán sai từ Provider
  final Function(String) onPressed;  // Hàm gửi chữ cái ra màn hình chính

  // TÁC DỤNG CỦA super.key:
  // Nhận cái nhãn ID 'ban_phim_game' đó, nộp lên lớp cha StatelessWidget để Flutter biết:
  // "Đây vẫn là cái bàn phím QWERTY cũ nhé, chỉ là dữ liệu phím sai đổi từ [] thành ['G', 'K'] thôi,
  // hãy giữ nguyên cấu trúc các nút bấm và chỉ nhuộm ĐỎ phím G và K thôi, đừng đập đi xây lại cả bàn phím!"
  const KeyboardView({
    super.key,
    required this.excludedLetters,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(4.0), // Tạo khoảng cách viền 4 pixel
        child: Column(
          children: [
            // Vòng lặp duyệt qua 3 hàng phím để xếp theo chiều dọc
            for (int i = 0; i < keysList.length; i++)
              Row(
                // Chuyển mảng ký tự thành các Widget nút bấm nằm ngang
                children: keysList[i]
                    .map((e) => VirtualKey(
                          letter: e,
                          excluded: excludedLetters.contains(e), // Check phím lỗi
                          onPress: (value) {  // Truyền sự kiện bấm
                            onPressed(value);
                          },
                        ))
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class VirtualKey extends StatelessWidget {
  final String letter;           // Ký tự hiển thị trên nút bấm
  final bool excluded;           // Trạng thái phím đúng/sai (để đổi màu)
  final Function(String) onPress; // Hàm kích hoạt gửi chữ khi bấm

  const VirtualKey({
    super.key,
    required this.letter,
    required this.excluded,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      // Ép các nút tự dãn đều kích thước vừa khít hàng ngang
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: excluded ? Colors.red : Colors.black,  // Sai tô ĐỎ, đúng tô ĐEN
          foregroundColor: Colors.white, // Màu chữ mặc định là TRẮNG
          padding: EdgeInsets.zero, // Xóa khoảng đệm lề để tránh méo chữ
        ),
        onPressed: () {
          onPress(letter);  // Bấm nút sẽ gửi chữ cái của chính nó ra
        },
        child: Text(letter),
      ),
    );
  }
}

// ======================================================================
// BẢN GIẢI THÍCH CHI TIẾT TỪNG BƯỚC - FILE KEYBOARD_VIEW.DART
// ======================================================================
//
// 1. BIẾN TOÀN CỤC KEYS_LIST:
// - Định nghĩa cấu trúc mảng lồng mảng (List<List<String>>). Nó lưu trữ 3 hàng phím độc lập. Việc xếp sẵn như thế này giúp chúng ta dùng vòng lặp quét qua để vẽ giao diện nhanh hơn, thay vì phải viết mã tạo từng nút bấm thủ công cho cả 26 chữ cái.
//
// 2. CÁC THUỘC TÍNH CỦA KEYBOARDVIEW:
// - final List<String> excludedLetters: Đây là mảng chứa các chữ cái đoán sai nhận từ HurdleProvider. Mỗi khi Provider thông báo đổi dữ liệu, danh sách này cập nhật, giúp bàn phím nhận diện phím nào cần phải đổi sang màu đỏ để cảnh báo người chơi.
// - final Function(String) onPressed: Đây là một hàm đóng vai trò là "Cổng truyền tin". Bàn phím ảo chỉ có nhiệm vụ hiển thị, nó không có logic xử lý game. Khi người dùng bấm nút, hàm này nhận chữ cái và đẩy ngược lên màn hình WordHurdlePage để xử lý nạp chữ vào bàn cờ.
//
// 3. LOGIC QUÉT VÒNG LẶP DỰNG GIAO DIỆN (WIDGET TREE):
// - Column: Gom 3 hàng phím lại và xếp chúng thẳng đứng từ trên xuống dưới.
// - for (int i = 0; i < keysList.length; i++): Vòng lặp chạy 3 lần tương ứng với 3 chỉ số hàng phím (0, 1, 2).
// - Row: Tạo ra một hàng ngang để chứa các phím của hàng đó.
// - .map((e) => ...): Hàm này chạy qua từng chữ cái 'e' trong hàng phím hiện tại, gói chữ cái đó vào trong một widget nút bấm tùy chỉnh tên là 'VirtualKey'.
// - excludedLetters.contains(e): Sử dụng hàm chứa (.contains) để kiểm tra xem chữ cái 'e' hiện tại có nằm trong danh sách đoán sai hay không. Nếu có, nó sẽ trả về 'true', báo hiệu cho nút bấm biết để chuyển màu.
// - .toList(): Chuyển đổi toàn bộ kết quả sau khi duyệt .map() thành một danh sách các Widget hợp lệ để Row có thể nạp vào hiển thị.
//
// 4. CẤU TRÚC VÀ LOGIC CỦA PHÍM ẢO (VIRTUALKEY):
// - Expanded: Đây là widget cực kỳ quan trọng. Nếu không có nó, các nút bấm sẽ giữ nguyên kích thước mặc định, hàng phím 10 chữ sẽ dài hơn chiều rộng màn hình điện thoại và gây ra lỗi tràn viền (Pixel overflow màu sọc vàng đen). Expanded ép các nút phải tự co giãn, chia đều khoảng trống để 10 nút tự nằm gọn gàng vừa khít trên 1 hàng ngang của mọi kích cỡ thiết bị.
// - backgroundColor: excluded ? Colors.red : Colors.black : Sử dụng toán tử điều kiện 3 ngôi. Hệ thống kiểm tra biến 'excluded'. Nếu biến này bằng 'true' (tức chữ này đoán sai hoàn toàn), phím bấm lập tức đổi sang nền màu ĐỎ. Nếu biến này là 'false' (chưa đoán hoặc đoán đúng), phím giữ màu ĐEN.
// - padding: EdgeInsets.zero: Thiết lập khoảng cách đệm bằng 0. Khi ứng dụng chạy trên các màn hình điện thoại nhỏ, nếu nút bấm có khoảng đệm lề bên trong mặc định quá lớn, chữ cái hiển thị sẽ bị bóp nghẹt hoặc biến mất. Đưa về zero giúp chữ luôn nằm chính giữa phím một cách an toàn.
// - onPressed: () { onPress(letter); }: Đăng ký sự kiện click chuột/chạm tay cho nút bấm. Khi được kích hoạt, nó sẽ gọi hàm onPress được truyền từ tầng cha và nạp chính ký tự của nó (letter) vào làm tham số đầu ra.
// ======================================================================