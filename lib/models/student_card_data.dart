// StudentCardData: dữ liệu trích xuất từ thẻ sinh viên (OCR + barcode)
class StudentCardData {
  final String name;           // Họ tên (từ OCR)
  final String mssv;           // Mã số sinh viên (từ barcode hoặc OCR)
  final String dateOfBirth;    // Ngày sinh định dạng dd/MM/yyyy
  final String faculty;        // Ngành học (từ OCR với nhãn "Ngành:")
  final String academicYear;   // Niên khóa định dạng "YYYY - YYYY"
  final String? imagePath;     // Đường dẫn file ảnh thẻ (null nếu nhập tay)

  const StudentCardData({
    required this.name,
    required this.mssv,
    required this.dateOfBirth,
    required this.faculty,
    required this.academicYear,
    this.imagePath,
  });

  // Empty — dùng khi user chọn nhập tay
  factory StudentCardData.empty() => const StudentCardData(
        name: '',
        mssv: '',
        dateOfBirth: '',
        faculty: '',
        academicYear: '',
      );

  // Chuyển đổi sang map để truyền qua Navigator arguments
  Map<String, String> toArgumentMap() => {
        'ocr_name': name,
        'ocr_mssv': mssv,
        'ocr_dob': dateOfBirth,
        'ocr_faculty': faculty,
        'ocr_academicYear': academicYear,
        'ocr_imagePath': imagePath ?? '',
      };

  // Tái tạo từ Navigator arguments (step3 sử dụng)
  factory StudentCardData.fromArgumentMap(Map<String, String> map) =>
      StudentCardData(
        name: map['ocr_name'] ?? '',
        mssv: map['ocr_mssv'] ?? '',
        dateOfBirth: map['ocr_dob'] ?? '',
        faculty: map['ocr_faculty'] ?? '',
        academicYear: map['ocr_academicYear'] ?? '',
        imagePath: map['ocr_imagePath'],
      );

  bool get hasData => name.isNotEmpty || mssv.isNotEmpty;
}
