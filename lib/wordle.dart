class Wordle {
  String letter;
  bool existsInTarget;
  bool doesNotExistInTarget;

  Wordle({
    required this.letter,
    this.existsInTarget = false,
    this.doesNotExistInTarget = false,
  });
}
// ======================================================================
// BẢN GIẢI THÍCH CHI TIẾT TỪNG DÒNG CODE - CLASS WORDLE (FILE: WORDLE.DART)
// ======================================================================
//
// Dòng 1: class Wordle {
// -> Định nghĩa một lớp (khuôn mẫu) có tên là Wordle. Lớp này đóng vai trò là một Model (mô hình dữ liệu) để quản lý cấu trúc và trạng thái độc lập của từng ô vuông trên bàn cờ.
//
// Dòng 2:   String letter;
// -> Khai báo thuộc tính 'letter' kiểu chuỗi (String) để lưu ký tự chữ cái nằm trong ô đó (Ví dụ: 'A', 'B', hoặc chuỗi rỗng '' nếu người chơi chưa gõ chữ vào).
//
// Dòng 3:   bool existsInTarget;
// -> Khai báo biến 'existsInTarget' kiểu đúng/sai (bool). Biến này sẽ nhận giá trị 'true' nếu chữ cái trong ô có xuất hiện trong từ khóa bí mật, giúp giao diện biết để tô màu nền ô chữ sang màu sáng (trắng xám).
//
// Dòng 4:   bool doesNotExistInTarget;
// -> Khai báo biến 'doesNotExistInTarget' kiểu đúng/sai (bool). Biến này sẽ nhận giá trị 'true' nếu chữ cái trong ô hoàn toàn không có trong từ khóa bí mật, giúp giao diện biết để tô ô chữ thành màu tối (xanh đen) và khóa phím trên bàn phím ảo.
//
// Dòng 6:   Wordle({
// -> Khai báo hàm khởi tạo (Constructor) của lớp Wordle để thiết lập các giá trị ban đầu khi tạo ra một ô chữ mới. Hàm này sử dụng cơ chế truyền tham số theo tên (Named parameters) đặt trong cặp ngoặc nhọn {}.
//
// Dòng 7:     required this.letter,
// -> Từ khóa 'required' bắt buộc bạn phải truyền giá trị chữ cái vào khi khởi tạo ô chữ (Ví dụ: Wordle(letter: 'H')). Không được phép để trống thuộc tính này khi tạo mới.
//
// Dòng 8:     this.existsInTarget = false,
// -> Đặt giá trị mặc định ban đầu cho thuộc tính 'existsInTarget' là 'false'. Nghĩa là khi chữ cái vừa được gõ vào ô và chưa bấm nút Submit để kiểm tra, hệ thống mặc định xem như chữ đó chưa có trong từ khóa.
//
// Dòng 9:     this.doesNotExistInTarget = false,
// -> Đặt giá trị mặc định ban đầu cho thuộc tính 'doesNotExistInTarget' là 'false'. Nghĩa là ô chữ vừa gõ chưa bị coi là một lượt đoán sai khi chưa nhấn nút kiểm tra kết quả.
//
// Dòng 10:   });
// -> Kết thúc phần khai báo các tham số của hàm khởi tạo.
//
// Dòng 11: }
// -> Kết thúc toàn bộ lớp Wordle.
// ======================================================================

