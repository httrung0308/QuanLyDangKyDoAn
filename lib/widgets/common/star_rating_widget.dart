import 'package:flutter/material.dart';

/// Interactive 5-star rating row with label.
// StatelessWidget: widget không có trạng thái nội bộ
// StarRatingWidget hiển thị một hàng đánh giá sao tương tác (1-5 sao)
// Dùng trong màn hình peer review để sinh viên đánh giá nhau
class StarRatingWidget extends StatelessWidget {
  final String label; // nhãn mô tả tiêu chí đánh giá (ví dụ: "Chuyên cần", "Đóng góp")
  final int rating; // điểm hiện tại từ 1 đến 5
  // ValueChanged<int>: kiểu hàm nhận vào int, gọi khi người dùng chọn số sao mới
  final ValueChanged<int> onChanged;

  const StarRatingWidget({
    super.key,
    required this.label,
    required this.rating,
    required this.onChanged,
  });

  // build(): tạo ra hàng đánh giá sao
  @override
  Widget build(BuildContext context) {
    // Row: xếp nhãn, các ngôi sao và điểm số theo chiều ngang
    return Row(
      children: [
        // SizedBox(width: 90): giới hạn chiều rộng nhãn để căn hàng đều nhau
        SizedBox(
          width: 90,
          child: Text(label, style: const TextStyle(fontSize: 13)),
        ),
        // List.generate(5, ...): tạo danh sách 5 phần tử (chỉ số 0-4)
        ...List.generate(5, (i) {
          // Sao thứ i được tô màu nếu i < rating (chỉ số bắt đầu từ 0)
          // Ví dụ: rating=3 → i=0,1,2 được tô; i=3,4 rỗng
          final filled = i < rating;
          // GestureDetector: bắt sự kiện chạm/click cho bất kỳ widget nào
          return GestureDetector(
            // Khi nhấn sao thứ i, đánh giá mới = i+1 (vì i bắt đầu từ 0)
            onTap: () => onChanged(i + 1),
            child: Icon(
              // filled ? star đặc : star rỗng (viền)
              filled ? Icons.star : Icons.star_border,
              // Màu vàng cho cả sao đặc và sao rỗng (để nhất quán màu sắc)
              color: Colors.amber[600],
              size: 28,
            ),
          );
        }),
        const SizedBox(width: 8),
        // Hiển thị điểm số dạng "3/5" để rõ ràng hơn
        Text(
          '$rating/5',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }
}
