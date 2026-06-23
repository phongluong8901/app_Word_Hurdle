import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:word_hurdle_puzzle/helper_functions.dart'; // Chứa hàm showMsg, showResult
import 'package:word_hurdle_puzzle/hurdle_provider.dart';
import 'package:word_hurdle_puzzle/keyboard_view.dart';
import 'package:word_hurdle_puzzle/wordle_view.dart';

//// CLASS 1: KHUNG VỎ NGOÀI (Bị hủy và đúc lại liên tục mỗi khi giao diện thay đổi)
class WordHurdlePage extends StatefulWidget {
  // const: Biến màn hình này thành hằng số, giúp Flutter nạp từ bộ nhớ cache khi vẽ lại giao diện (tăng tốc độ app).
  // {super.key}: Nhận mã số định danh 'key' từ bên ngoài và chuyển tiếp thẳng lên lớp cha 'StatefulWidget' xử lý.
  const WordHurdlePage({super.key});

  @override
  // Lệnh kết nối: Chỉ định Class 2 làm nơi giữ hồn và thuật toán vẽ cho Khung vỏ này
  State<WordHurdlePage> createState() => _WordHurdlePageState();
}

// CLASS 2: BỘ NÃO & RUỘT (Sống dai, không bị hủy, chứa dữ liệu thay đổi và hàm build)
class _WordHurdlePageState extends State<WordHurdlePage> {
  @override
  void didChangeDependencies() {
    // Gọi hàm khởi tạo dữ liệu game (chỉ chạy 1 lần duy nhất khi ứng dụng nạp trang)
    // 1. Chèn code của bạn: Ép bộ não Provider chạy hàm init() ngay lúc màn hình vừa được thiết lập xong.
    Provider.of<HurdleProvider>(context, listen: false).init();
    // 2. super.didChangeDependencies(): Gọi lại hàm gốc của lớp cha để Flutter tự làm các thủ tục hệ thống ngầm bên dưới.
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Word Hurdle'),
      ),
      body: Center(
        child: Column(
          children: [
            // 1. VÙNG BÀN CỜ GRIDVIEW (Chiếm trọn phần khoảng trống phía trên)
            Expanded(
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.70, // Giới hạn chiều rộng bàn cờ = 70% màn hình
                child: Consumer<HurdleProvider>(  // Consumer: Giống như một cái "Ăng-ten" thu sóng, chuyên đi tìm và hứng dữ liệu từ HurdleProvider
                  // builder: Hàm chịu trách nhiệm vẽ lại giao diện mỗi khi nhận được tín hiệu thay đổi
                  // - provider: Chính là thực thể bộ não HurdleProvider chứa dữ liệu game (totalWords, hurdleBoard...)
                  builder: (context, provider, child) => GridView.builder(  // Bộ ba tham số này do thư viện Provider tự động nạp vào cho bạn khi app chạy
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5, // Chia bàn cờ thành đúng 5 cột dọc
                      mainAxisSpacing: 4,  // Khoảng cách giữa các hàng là 4px
                      crossAxisSpacing: 4, // Khoảng cách giữa các cột là 4px
                    ),
                    itemCount: provider.hurdleBoard.length, // Tổng số ô vuông là 30
                    itemBuilder: (context, index) {
                      final wordle = provider.hurdleBoard[index];
                      return WordleView(wordle: wordle); // Vẽ từng ô vuông chữ cái
                    },
                  ),
                ),
              ),
            ),

            // 2. VÙNG BÀN PHÍM ẢO (Nằm ở giữa)
            Consumer<HurdleProvider>(
              builder: (context, provider, child) => KeyboardView(
                excludedLetters: provider.excludedLetters, // Truyền các phím đoán sai để nhuộm đỏ
                onPressed: (value) {
                  provider.inputLetter(value); // Nhận ký tự gõ từ phím ảo và điền lên bàn cờ
                },
              ),
            ),

            // 3. VÙNG NÚT CHỨC NĂNG DELETE / SUBMIT (Nằm ở dưới cùng)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Consumer<HurdleProvider>(
                builder: (context, provider, child) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Chia đều khoảng cách 2 nút
                  children: [
                    ElevatedButton(
                      onPressed: () => provider.deleteLetter(), // Bấm nút xóa chữ cái liền trước
                      child: const Text('DELETE'),
                    ),
                    ElevatedButton(
                      onPressed: () => _handleInput(provider), // Bấm nút để nộp câu trả lời và check kết quả
                      child: const Text('SUBMIT'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HÀM KIỂM TRA LOGIC KHI BẤM NÚT SUBMIT
  _handleInput(HurdleProvider provider) {
    // Bước 1: Check xem từ người dùng gõ có nằm trong từ điển tiếng Anh không
    if (!provider.isAValidWord) {
      showMsg(context, 'Not a word in my dictionary'); // Nếu gõ lụi chữ vô nghĩa, hiện thông báo lỗi và dừng lại
      return;
    }
    // Bước 2: Nếu đủ 5 chữ, kích hoạt hàm kiểm tra đúng/sai của Provider
    if (provider.shouldCheckForAnswer) {
      provider.checkAnswer();
    }
    // Bước 3: Nếu thắng cuộc (wins == true), hiển thị Dialog chúc mừng và nút Play Again
    if (provider.wins) {
      showResult(
        context: context,
        title: 'You Win!!!',
        body: 'The word was ${provider.targetWord}',
        onPlayAgain: () {
          Navigator.pop(context); // 1. CHẠY TRƯỚC: Biến 'context' định vị cái Dialog -> Lệnh pop lập tức ĐÓNG/XÓA cái Dialog này khỏi màn hình.
          provider.reset();       // Tạo ván chơi mới
        },
        onCancel: () => Navigator.pop(context),
      );
    }
    // Bước 4: Nếu hết lượt đoán (noAttemptsLeft == true), hiển thị Dialog báo Thua cuộc
    else if (provider.noAttemptsLeft) {
      showResult(
        context: context,
        title: 'You lost!!',
        body: 'The word was ${provider.targetWord}',
        onPlayAgain: () {
          Navigator.pop(context);
          provider.reset();
        },
        onCancel: () => Navigator.pop(context),
      );
    }
  }
}

// ======================================================================
// BẢN GIẢI THÍCH CHI TIẾT SÂU - FILE WORD_HURDLE_PAGE.DART
// ======================================================================
//
// 1. VÒNG ĐỜI DIDCHANGEDEPENDENCIES() VÀ KHỞI TẠO GAME:
// - Nhiều bạn thắc mắc tại sao không gọi hàm khởi tạo trong initState()? Trong Flutter, khi bạn muốn dùng Provider hoặc gọi các hàm có chứa biến 'context', nếu đặt ở initState() hệ thống sẽ bị lỗi vì lúc đó widget chưa gắn hoàn toàn vào cây widget.
// - Hàm didChangeDependencies() chạy ngay sau initState() và là nơi lý tưởng nhất để gọi 'Provider.of<HurdleProvider>(context, listen: false).init()'. Hàm này giúp lọc từ điển, bốc từ khóa bí mật và dọn sẵn bàn cờ rỗng ngay trước khi màn hình kịp vẽ lên mắt người dùng. Thuộc tính 'listen: false' là bắt buộc để tránh việc widget bị rebuild lặp vô hạn.
//
// 2. CẤU TRÚC BÀN CỜ GRIDVIEW.BUILDER:
// - Bàn cờ 6 hàng x 5 cột được bọc trong một widget Expanded để nó co giãn chiếm trọn toàn bộ không gian trống phía trên của màn hình điện thoại.
// - 'MediaQuery.of(context).size.width * 0.70': Ép độ rộng của bàn cờ chỉ bằng 70% chiều ngang màn hình. Điều này giúp bàn cờ Wordle trông thon gọn, cân đối ở chính giữa giống hệt như game gốc của tờ New York Times, thay vì bị bè ngang ra hết cỡ.
// - 'crossAxisCount: 5': Cấu hình quan trọng nhất của SliverGridDelegate, chia không gian lưới ngang thành đúng 5 phần bằng nhau, tương ứng với từ khóa gồm 5 chữ cái.
// - 'Consumer<HurdleProvider>': Đây là một cái "Phễu hứng dữ liệu". Mỗi khi người dùng gõ chữ, hàm notifyListeners() ở Provider rung chuông, Consumer sẽ nghe thấy và chỉ ép duy nhất khối GridView này vẽ lại ký tự mới, giúp ứng dụng tiết kiệm hiệu năng tối đa.
//
// 3. LOGIC XỬ LÝ SỰ KIỆN NÚT BẤM (KEYBOARD VÀ BUTTONS):
// - KeyboardView nhận vào hàm nạp chữ 'provider.inputLetter(value)' thông qua cổng onPressed. Nhờ đó, người dùng cứ bấm chữ nào trên phím ảo, chữ đó lập tức bay thẳng lên ô tiếp theo của bàn cờ.
// - Row (chứa DELETE và SUBMIT): Nằm cố định dưới đáy màn hình. Nút DELETE gọi thẳng hàm lùi con trỏ và xóa chữ cái của Provider. Nút SUBMIT không gọi hàm của Provider ngay mà phải đi qua một bộ lọc kiểm tra cục bộ tên là '_handleInput(provider)'.
//
// 4. LOGIC CHẠY CỦA HÀM BỘ LỌC CỤC BỘ (_HANDLEINPUT):
// - Hàm này đóng vai trò là trọng tài kiểm soát trạng thái trò chơi trực tiếp trên giao diện:
// + Chặn chữ vô nghĩa (!provider.isAValidWord): Nếu người dùng cố tình gõ cụm chữ không có nghĩa trong từ điển (Ví dụ: QWERT), hàm showMsg() lập tức hiện thông báo cảnh báo, lệnh 'return' được kích hoạt để ngắt hàm ngay tại chỗ, không cho phép gửi lên hệ thống kiểm tra đáp án.
// + So khớp đáp án (provider.checkAnswer()): Nếu từ gõ hợp lệ và đủ 5 chữ, Provider tiến hành so khớp với từ khóa bí mật để tính toán thắng/thua hoặc đổi màu ô chữ.
// + Hiện kết quả (showResult): Sử dụng câu lệnh rẽ nhánh 'if (provider.wins)' hoặc 'else if (provider.noAttemptsLeft)'. Khi một trong hai điều kiện này thỏa mãn, một hộp thoại Dialog bật lên giữa màn hình chặn toàn bộ tương tác. Nếu người chơi bấm nút 'PLAY AGAIN' (Chơi lại), hàm 'Navigator.pop(context)' sẽ ẩn Dialog đi, đồng thời lệnh 'provider.reset()' được gọi để xóa sạch toàn bộ dữ liệu ván cũ, tự động đổi từ khóa mới để bắt đầu một vòng lặp game mới toanh.
// ======================================================================