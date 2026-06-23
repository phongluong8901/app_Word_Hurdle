import 'package:flutter/material.dart'; //Nhập thư viện Material Design của Flutter để dùng các widget giao diện
import 'package:word_hurdle_puzzle/wordle.dart'; //Nhập model Wordle để lấy dữ liệu chữ cái và trạng thái đúng/sai của ô chữ

//Định nghĩa lớp WordleView là một StatelessWidget (Widget giao diện tĩnh). Nó không tự thay đổi trạng thái nội tại mà chỉ vẽ lại khi nhận vào dữ liệu 'wordle' mới từ bên ngoài truyền vào
class WordleView extends StatelessWidget {
  final Wordle wordle;  //Khai báo thuộc tính 'wordle' bắt buộc phải truyền vào, chứa thông tin của ô chữ hiện tại cần vẽ.

  // 1. Cặp ngoặc nhọn {}: Ép các tham số bên trong thành "Named Parameters" (Tham số gọi bằng tên).
  // 2. super.key: Chuyển tiếp mã định danh lên class cha để quản lý vị trí Widget trên màn hình.
  const WordleView({super.key, required this.wordle}); //Hàm khởi tạo của WordleView, yêu cầu tham số bắt buộc 'wordle'.

  //--- PHẦN 2: HÀM BUILD VÀ LOGIC ĐỔI MÀU NỀN Ô CHỮ (DECORATION) ---
  @override
  //Hàm build bắt buộc của mỗi Widget, chịu trách nhiệm vẽ cấu trúc đồ họa lên màn hình.
  Widget build(BuildContext context) {
    return Container( //Dùng Container làm hộp bọc ngoài để tạo khung hình dáng, kích thước và màu nền cho ô chữ.
      alignment: Alignment.center, //Căn chỉnh nội dung con bên trong (chữ cái) nằm chính giữa ô vuông/hình tròn.
      decoration: BoxDecoration(  //Bộ trang trí giao diện cho Container (bo góc, tô màu nền, tạo viền).
        shape: BoxShape.circle,
        color: wordle.existsInTarget
            ? Colors.white60
            : wordle.doesNotExistInTarget
                ? Colors.blueGrey.shade700
                : null,
        border: Border.all(
          color: Colors.amber,
          width: 1.5,
        ),
      ),
      child: Text(
        wordle.letter,
        style: TextStyle(
          fontSize: 16,
          color: wordle.existsInTarget ? Colors.black :
              wordle.doesNotExistInTarget ? Colors.white54
                  : Colors.white,
        ),
      ),
    );
  }
}


// ======================================================================
// BẢN GIẢI THÍCH CHI TIẾT TỪNG PHẦN - CLASS WORDLEVIEW (WORDLE_VIEW.DART)
// ======================================================================
//
// --- PHẦN 1: KHAI BÁO THƯ VIỆN & THUỘC TÍNH WIDGET ---
//
// - import 'package:flutter/material.dart';
// -> Nhập thư viện Material Design của Flutter để dùng các widget giao diện (Container, Text, Colors...).
// - import 'package:word_hurdle_puzzle/wordle.dart';
// -> Nhập model Wordle để lấy dữ liệu chữ cái và trạng thái đúng/sai của ô chữ.
// - class WordleView extends StatelessWidget {
// -> Định nghĩa lớp WordleView là một StatelessWidget (Widget giao diện tĩnh). Nó không tự thay đổi trạng thái nội tại mà chỉ vẽ lại khi nhận vào dữ liệu 'wordle' mới từ bên ngoài truyền vào.
// - final Wordle wordle;
// -> Khai báo thuộc tính 'wordle' bắt buộc phải truyền vào, chứa thông tin của ô chữ hiện tại cần vẽ.
// - const WordleView({super.key, required this.wordle});
// -> Hàm khởi tạo của WordleView, yêu cầu tham số bắt buộc 'wordle'.
//
//
// --- PHẦN 2: HÀM BUILD VÀ LOGIC ĐỔI MÀU NỀN Ô CHỮ (DECORATION) ---
//
// - @override Widget build(BuildContext context) { ... }
// -> Hàm build bắt buộc của mỗi Widget, chịu trách nhiệm vẽ cấu trúc đồ họa lên màn hình.
// - return Container( ... )
// -> Dùng Container làm hộp bọc ngoài để tạo khung hình dáng, kích thước và màu nền cho ô chữ.
// - alignment: Alignment.center,
// -> Căn chỉnh nội dung con bên trong (chữ cái) nằm chính giữa ô vuông/hình tròn.
// - decoration: BoxDecoration( ... )
// -> Bộ trang trí giao diện cho Container (bo góc, tô màu nền, tạo viền).
// - shape: BoxShape.circle,
// -> Định hình ô chữ hiển thị thành HÌNH TRÒN thay vì hình vuông mặc định.
// - color: wordle.existsInTarget ? Colors.white60 : wordle.doesNotExistInTarget ? Colors.blueGrey.shade700 : null,
// -> Sử dụng toán tử điều kiện 3 ngôi lồng nhau để quyết định màu nền dựa vào dữ liệu:
// + Nếu wordle.existsInTarget == true (Chữ đoán ĐÚNG): Tô nền màu trắng xám (white60).
// + Nếu không phải, xét tiếp: Nếu wordle.doesNotExistInTarget == true (Chữ đoán SAI): Tô nền màu xám xanh tối (blueGrey.shade700).
// + Nếu cả hai đều false (Người dùng mới gõ chữ, chưa bấm Submit): Để trống không tô màu nền (null).
// - border: Border.all(color: Colors.amber, width: 1.5),
// -> Tạo một đường viền bo quanh hình tròn màu hổ phách (vàng đậm - Colors.amber) với độ dày đường viền là 1.5 pixel.
//
//
// --- PHẦN 3: HIỂN THỊ CHỮ CÁI VÀ LOGIC ĐỔI MÀU CHỮ (CHILD) ---
//
// - child: Text(wordle.letter, style: TextStyle( ... ))
// -> Widget con nằm bên trong hình tròn là một đoạn văn bản (Text) hiển thị chữ cái hiện tại (wordle.letter).
// - fontSize: 16,
// -> Đặt cỡ chữ cho chữ cái hiển thị là 16.
// - color: wordle.existsInTarget ? Colors.black : wordle.doesNotExistInTarget ? Colors.white54 : Colors.white,
// -> Logic đổi màu chữ để tương phản tốt với màu nền dựa vào trạng thái:
// + Nếu chữ đoán ĐÚNG (nền màu trắng xám): Đổi chữ sang màu ĐEN (Colors.black) để dễ nhìn.
// + Nếu chữ đoán SAI (nền màu xám xanh tối): Đổi chữ sang màu TRẮNG MỜ (Colors.white54).
// + Nếu chữ mới gõ chưa check (chưa có nền): Để chữ màu TRẮNG SÁNG (Colors.white).
// ======================================================================