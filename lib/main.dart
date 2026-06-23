import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart'; // Thư viện hiển thị hiệu ứng Loading toàn cục
import 'package:word_hurdle_puzzle/hurdle_provider.dart';
import 'package:word_hurdle_puzzle/word_hurdle_page.dart';
import 'package:provider/provider.dart';

void main() {
  // Đảm bảo mọi thành phần cốt lõi của hệ thống Flutter được khởi tạo xong trước khi chạy app
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi chạy ứng dụng và bao bọc toàn bộ app bằng ChangeNotifierProvider để chia sẻ dữ liệu game
  runApp(ChangeNotifierProvider(
      // 1. CHẠY TRƯỚC: Khởi tạo vùng nhớ cho bộ não game (Chưa chạy các hàm bên trong như init, inputLetter...)
      create: (context) => HurdleProvider(), // Tạo ra thực thể bộ não quản lý game
      // 2. CHẠY SAU: Nạp giao diện ứng dụng chính vào cây Widget
      child: const MyApp()));                 // Kích hoạt giao diện ứng dụng chính
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Báo cho Flutter biết ta đang "ĐỔI RUỘT" (ghi đè) hàm build có sẵn của StatelessWidget bằng thuật toán vẽ giao diện do ta tự viết.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // Cấu hình bảng màu tự động sinh ra dựa trên màu chủ đạo là TÍM ĐẬM
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark, // Cấu hình giao diện chế độ NỀN TỐI (Dark Mode)
        ),
        useMaterial3: true, // Kích hoạt bộ giao diện Material Design phiên bản 3 mới nhất
      ),
      builder: EasyLoading.init(), // Đăng ký thư viện EasyLoading để quản lý các hộp thoại tải/thông báo
      home: const WordHurdlePage(), // Khai báo màn hình đầu tiên xuất hiện khi mở app là trang chơi Wordle
    );
  }
}

// ======================================================================
// BẢN GIẢI THÍCH CHI TIẾT SÂU - FILE MAIN.DART (CỬA NGÕ KHỞI CHẠY APP)
// ======================================================================
//
// --- PHẦN 1: HÀM MAIN() VÀ CƠ CHẾ ĐĂNG KÝ PROVIDER TOÀN CỤC ---
//
// 1. Lệnh 'WidgetsFlutterBinding.ensureInitialized()':
// - Đây là câu lệnh bắt buộc phải gọi khi bạn muốn thực thi các mã lập trình không phải của Flutter (như liên kết kênh native, cấu hình file từ điển, đọc ghi file hệ thống) trước khi lệnh runApp() được kích hoạt. Nó đảm bảo toàn bộ hạ tầng phần cứng và engine đồ họa bên dưới đã sẵn sàng.
//
// 2. Mô hình 'ChangeNotifierProvider':
// - Đây là cấu trúc "Bao bọc quản lý" cực kỳ quan trọng trong mô hình State Management bằng thư viện Provider.
// - 'create: (context) => HurdleProvider()': Dòng này sẽ đúc ra một vùng nhớ duy nhất lưu trữ thực thể bộ não của game (HurdleProvider).
// - Vì ChangeNotifierProvider được đặt làm "Cha tuyệt đối" bọc bên ngoài widget 'MyApp', nên tất cả các màn hình con, cháu, chắt nằm sâu bên trong ứng dụng (như WordHurdlePage, KeyboardView, WordleView) đều có quyền kết nối và lấy dữ liệu từ HurdleProvider này mà không cần phải truyền biến thủ công qua từng hàm khởi tạo.
//
//
// --- PHẦN 2: CẤU HÌNH CỦA WIDGET GỐC MYAPP (MATERIALAPP) ---
//
// 1. Quản lý chủ đề giao diện (ThemeData):
// - 'ColorScheme.fromSeed': Flutter tự động tính toán toán học để lấy màu Tím đậm (Colors.deepPurple) làm gốc, sau đó tự sinh ra các dải màu bổ trợ tương phản (Màu viền, màu chữ, màu nút bấm) sao cho đồng bộ về thẩm mỹ.
// - 'brightness: Brightness.dark': Ép ứng dụng hiển thị ở chế độ Dark Mode (Nền tối). Điều này rất phù hợp với một tựa game giải đố chữ như Wordle để làm nổi bật các ô chữ màu vàng/xám/xanh đen trên màn hình.
//
// 2. Cấu hình cắm thư viện bổ trợ (Builder & Home):
// - 'builder: EasyLoading.init()': Hàm builder của MaterialApp cho phép chúng ta can thiệp vào cách Flutter dựng tầng màn hình cao nhất. EasyLoading.init() sẽ lồng một layer vô hình đè lên toàn ứng dụng. Nhờ vậy, bất kỳ lúc nào bạn cần hiện popup loading hoặc thông báo, bạn chỉ cần gọi lệnh của EasyLoading mà không cần truyền biến 'context' rườm rà.
// - 'home: const WordHurdlePage()': Định nghĩa điểm neo xuất phát. Khi màn hình splash logo Flutter biến mất, trang game WordHurdlePage sẽ ngay lập tức được nạp lên để người dùng bắt đầu ván chơi.
// ======================================================================
