import 'dart:math';

import 'package:flutter/foundation.dart'; //Cung cấp lớp ChangeNotifier để quản lý trạng thái và giao tiếp với UI.
import 'package:english_words/english_words.dart' as words; //Nhập thư viện chứa bộ từ điển tiếng Anh và đặt tên rút gọn là 'words'

import 'wordle.dart'; //Nhập model Wordle để sử dụng cấu trúc ô chữ.
//Tạo lớp HurdleProvider kế thừa ChangeNotifier, giúp phát thông báo khi dữ liệu thay đổi để UI vẽ lại.
class HurdleProvider extends ChangeNotifier {
  final random = Random.secure(); //Bộ sinh số ngẫu nhiên bảo mật cao để chọn từ khóa ngẫu nhiên.
  List<String> totalWords = []; //Danh sách chứa toàn bộ các từ tiếng Anh hợp lệ có độ dài bằng 5
  List<String> rowInputs = []; //Danh sách lưu các ký tự chữ cái người dùng đang gõ ở hàng hiện tại (Tối đa 5 ký tự).
  List<String> excludedLetters = []; //Danh sách chứa các chữ cái đã đoán sai (dùng để chuyển phím sang màu đỏ)
  List<Wordle> hurdleBoard = []; //Mảng lưu 30 ô chữ đại diện cho toàn bộ bàn cờ (6 hàng x 5 cột).
  String targetWord = ''; //Từ khóa bí mật (đáp án chính xác) của lượt chơi hiện tại (Ví dụ: 'APPLE').
  int count = 0; //Đếm số chữ cái người dùng đã nhập ở hàng hiện tại (chạy từ 0 đến 5)
  int index = 0; //Con trỏ toàn cục trên bàn cờ 30 ô (chạy từ 0 đến 29) để biết chữ gõ tiếp theo nằm ở ô nào.
  final lettersPerRow = 5; //Hằng số quy định số chữ cái tối đa trên mỗi hàng là 5 chữ.
  final totalAttempts = 6; //Hằng số quy định số lượt đoán tối đa là 6 hàng.
  int attempts = 0; //Lưu lượt đoán hiện tại của người chơi (bắt đầu từ hàng 0).
  bool wins = false; //Trạng thái thắng cuộc của game, mặc định ban đầu là false.

  // --- PHẦN 2: CÁC THUỘC TÍNH GETTERS (LẤY DỮ LIỆU TỰ ĐỘNG) ---
  bool get shouldCheckForAnswer => rowInputs.length == lettersPerRow; //Trả về true khi người dùng đã gõ đủ 5 ký tự ở hàng hiện tại, báo hiệu nút SUBMIT sẵn sàng kích hoạt.

  bool get noAttemptsLeft => attempts == totalAttempts; //Trả về true nếu người chơi đã dùng hết 6 lượt đoán mà vẫn chưa tìm ra từ khóa (Thua cuộc).

  // --- PHẦN 3: LOGIC KHỞI TẠO VÀ TẠO BÀN CỜ ---
  init() {
    //Hàm khởi chạy đầu tiên: Lọc từ điển lấy các từ có 5 chữ cái bằng hàm `.where()`, tạo bàn cờ rỗng và bốc từ ngẫu nhiên.
    totalWords = words.all.where((element) => element.length == 5).toList();
    generateBoard();
    generateRandomWord();
  }
  //Sinh ra mảng 30 thực thể Wordle rỗng để chuẩn bị hiển thị lên GridView.
  generateBoard() {
    hurdleBoard = List.generate(30, (index) => Wordle(letter: ''));
  }
  //Bốc ngẫu nhiên một từ trong totalWords, viết HOA lên bằng `.toUpperCase()` và in ra màn hình terminal bằng hàm print().
  generateRandomWord() {
    targetWord = totalWords[random.nextInt(totalWords.length)].toUpperCase();
    print(targetWord);
  }

  // --- PHẦN 4: XỬ LÝ NHẬP VÀ XÓA KÝ TỰ ---
  // Ghép mảng rowInputs thành từ hoàn chỉnh và kiểm tra từ đó có nằm trong từ điển tiếng Anh hay không.
  bool get isAValidWord => totalWords.contains(rowInputs.join('').toLowerCase());

  //Nhận ký tự gõ từ bàn phím. Nếu chưa đủ 5 chữ, thêm chữ vào rowInputs, gán chữ vào bàn cờ tại vị trí index, tăng index và gọi notifyListeners() để UI cập nhật chữ ngay lập tức.
  inputLetter(String letter) {
    if(count < lettersPerRow) {
      count++;
      rowInputs.add(letter);
      hurdleBoard[index] = Wordle(letter: letter);
      index++;
      //print(rowInputs);
      notifyListeners();
    }
  }

  //Xử lý khi bấm nút DELETE. Xóa chữ cái cuối trong rowInputs, đưa ô chữ liền trước về chuỗi rỗng trên bàn cờ, lùi count và index về 1 đơn vị, cập nhật giao diện.
  void deleteLetter() {
    if(rowInputs.isNotEmpty) {
      rowInputs.removeAt(rowInputs.length - 1);
      //print(rowInputs);
    }
    if(count > 0) {
      hurdleBoard[index - 1] = Wordle(letter: '');
      count--;
      index--;
    }
    notifyListeners();
  }

  // --- PHẦN 5: KIỂM TRA ĐÁP ÁN VÀ CHUYỂN HÀNG ---
  //ử lý khi bấm SUBMIT. Nếu từ vừa gõ trùng từ khóa mục tiêu, bật wins = true. Nếu sai, gọi hàm tô màu _markLetterOnBoard() và chuyển sang hàng kế tiếp bằng _goToNextRow().
  void checkAnswer() {
    final input = rowInputs.join('');
    if(targetWord == input) {
      wins = true;
    } else {
      _markLetterOnBoard();
      if(attempts < totalAttempts) {
        _goToNextRow();
      }
    }
  }

  //Chạy vòng lặp quét qua bàn cờ để nhuộm màu: Nếu chữ nằm trong từ khóa thì bật existsInTarget = true (màu sáng), nếu không có thì bật doesNotExistInTarget = true (màu tối) và thêm vào danh sách phím lỗi excludedLetters.
  void _markLetterOnBoard() {
    for(int i = 0; i < hurdleBoard.length; i++) {
      if(hurdleBoard[i].letter.isNotEmpty && targetWord.contains(hurdleBoard[i].letter)) {
        hurdleBoard[i].existsInTarget = true;
      } else if(hurdleBoard[i].letter.isNotEmpty && !targetWord.contains(hurdleBoard[i].letter)) {
        hurdleBoard[i].doesNotExistInTarget = true;
        excludedLetters.add(hurdleBoard[i].letter);
      }
    }
    notifyListeners();
  }

  //Tăng biến đếm số lượt attempts lên 1, đặt count = 0 và xóa sạch rowInputs để người dùng nhập hàng mới.
  void _goToNextRow() {
    attempts++;
    count = 0;
    rowInputs.clear();
  }

  //Đưa toàn bộ các chỉ số đếm, danh sách dữ liệu, trạng thái thắng/thua về giá trị mặc định ban đầu, sau đó sinh từ khóa mới và làm sạch bàn cờ để bắt đầu ván mới.
  reset() {
    count = 0;
    index = 0;
    rowInputs.clear();
    hurdleBoard.clear();
    excludedLetters.clear();
    attempts = 0;
    wins = false;
    targetWord = '';
    generateBoard();
    generateRandomWord();
    notifyListeners();
  }
}

// ======================================================================
// BẢN GIẢI THÍCH CHI TIẾT TỪNG PHẦN - CLASS HURDLEPROVIDER (HURDLE_PROVIDER.DART)
// ======================================================================
//
// --- PHẦN 1: KHAI BÁO THƯ VIỆN & KHỞI TẠO BIẾN ---
//
// - import 'dart:math';
// -> Thư viện toán học của Dart, cung cấp hàm Random để tạo số ngẫu nhiên.
// - import 'package:flutter/foundation.dart';
// -> Cung cấp lớp ChangeNotifier để quản lý trạng thái và giao tiếp với UI.
// - import 'package:english_words/english_words.dart' as words;
// -> Nhập thư viện chứa bộ từ điển tiếng Anh và đặt tên rút gọn là 'words'.
// - import 'wordle.dart';
// -> Nhập model Wordle để sử dụng cấu trúc ô chữ.
// - class HurdleProvider extends ChangeNotifier {
// -> Tạo lớp HurdleProvider kế thừa ChangeNotifier, giúp phát thông báo khi dữ liệu thay đổi để UI vẽ lại.
// - final random = Random.secure();
// -> Bộ sinh số ngẫu nhiên bảo mật cao để chọn từ khóa ngẫu nhiên.
// - List<String> totalWords = [];
// -> Danh sách chứa toàn bộ các từ tiếng Anh hợp lệ có độ dài bằng 5.
// - List<String> rowInputs = [];
// -> Danh sách lưu các ký tự chữ cái người dùng đang gõ ở hàng hiện tại (Tối đa 5 ký tự).
// - List<String> excludedLetters = [];
// -> Danh sách chứa các chữ cái đã đoán sai (dùng để chuyển phím sang màu đỏ).
// - List<Wordle> hurdleBoard = [];
// -> Mảng lưu 30 ô chữ đại diện cho toàn bộ bàn cờ (6 hàng x 5 cột).
// - String targetWord = '';
// -> Từ khóa bí mật (đáp án chính xác) của lượt chơi hiện tại (Ví dụ: 'APPLE').
// - int count = 0;
// -> Đếm số chữ cái người dùng đã nhập ở hàng hiện tại (chạy từ 0 đến 5).
// - int index = 0;
// -> Con trỏ toàn cục trên bàn cờ 30 ô (chạy từ 0 đến 29) để biết chữ gõ tiếp theo nằm ở ô nào.
// - final lettersPerRow = 5;
// -> Hằng số quy định số chữ cái tối đa trên mỗi hàng là 5 chữ.
// - final totalAttempts = 6;
// -> Hằng số quy định số lượt đoán tối đa là 6 hàng.
// - int attempts = 0;
// -> Lưu lượt đoán hiện tại của người chơi (bắt đầu từ hàng 0).
// - bool wins = false;
// -> Trạng thái thắng cuộc của game, mặc định ban đầu là false.
//
//
// --- PHẦN 2: CÁC THUỘC TÍNH GETTERS (LẤY DỮ LIỆU TỰ ĐỘNG) ---
//
// - bool get shouldCheckForAnswer => rowInputs.length == lettersPerRow;
// -> Trả về true khi người dùng đã gõ đủ 5 ký tự ở hàng hiện tại, báo hiệu nút SUBMIT sẵn sàng kích hoạt.
// - bool get noAttemptsLeft => attempts == totalAttempts;
// -> Trả về true nếu người chơi đã dùng hết 6 lượt đoán mà vẫn chưa tìm ra từ khóa (Thua cuộc).
//
//
// --- PHẦN 3: LOGIC KHỞI TẠO VÀ TẠO BÀN CỜ ---
//
// - init() { ... }
// -> Hàm khởi chạy đầu tiên: Lọc từ điển lấy các từ có 5 chữ cái bằng hàm `.where()`, tạo bàn cờ rỗng và bốc từ ngẫu nhiên.
// - generateBoard() { ... }
// -> Sinh ra mảng 30 thực thể Wordle rỗng để chuẩn bị hiển thị lên GridView.
// - generateRandomWord() { ... }
// -> Bốc ngẫu nhiên một từ trong totalWords, viết HOA lên bằng `.toUpperCase()` và in ra màn hình terminal bằng hàm print().
//
//
// --- PHẦN 4: XỬ LÝ NHẬP VÀ XÓA KÝ TỰ ---
//
// - bool get isAValidWord => totalWords.contains(rowInputs.join('').toLowerCase());
// -> Ghép mảng rowInputs thành từ hoàn chỉnh và kiểm tra từ đó có nằm trong từ điển tiếng Anh hay không.
// - inputLetter(String letter) { ... }
// -> Nhận ký tự gõ từ bàn phím. Nếu chưa đủ 5 chữ, thêm chữ vào rowInputs, gán chữ vào bàn cờ tại vị trí index, tăng index và gọi notifyListeners() để UI cập nhật chữ ngay lập tức.
// - void deleteLetter() { ... }
// -> Xử lý khi bấm nút DELETE. Xóa chữ cái cuối trong rowInputs, đưa ô chữ liền trước về chuỗi rỗng trên bàn cờ, lùi count và index về 1 đơn vị, cập nhật giao diện.
//
//
// --- PHẦN 5: KIỂM TRA ĐÁP ÁN VÀ CHUYỂN HÀNG ---
//
// - void checkAnswer() { ... }
// -> Xử lý khi bấm SUBMIT. Nếu từ vừa gõ trùng từ khóa mục tiêu, bật wins = true. Nếu sai, gọi hàm tô màu _markLetterOnBoard() và chuyển sang hàng kế tiếp bằng _goToNextRow().
// - void _markLetterOnBoard() { ... }
// -> Chạy vòng lặp quét qua bàn cờ để nhuộm màu: Nếu chữ nằm trong từ khóa thì bật existsInTarget = true (màu sáng), nếu không có thì bật doesNotExistInTarget = true (màu tối) và thêm vào danh sách phím lỗi excludedLetters.
// - void _goToNextRow() { ... }
// -> Tăng biến đếm số lượt attempts lên 1, đặt count = 0 và xóa sạch rowInputs để người dùng nhập hàng mới.
// - reset() { ... }
// -> Đưa toàn bộ các chỉ số đếm, danh sách dữ liệu, trạng thái thắng/thua về giá trị mặc định ban đầu, sau đó sinh từ khóa mới và làm sạch bàn cờ để bắt đầu ván mới.
// ======================================================================