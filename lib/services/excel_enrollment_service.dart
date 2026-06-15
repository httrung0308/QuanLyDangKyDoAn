import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

/* ExcelEnrollmentService: đọc file Excel do giảng viên upload.
   Runtime REST dùng danh sách MSSV để xác định sinh viên thuộc môn học. */
class ExcelEnrollmentService {
  ExcelEnrollmentService._();
  static final ExcelEnrollmentService instance = ExcelEnrollmentService._();

  /* pickAndParseMssvList: mở file picker, parse file xlsx đã chọn.
     Trả về danh sách MSSV dạng String nếu thành công.
     Trả về null nếu người dùng huỷ chọn file.
     Ném Exception nếu file không hợp lệ hoặc không tìm thấy cột MSSV. */
  Future<List<String>?> pickAndParseMssvList() async {
    // Mở file picker, chỉ chấp nhận .xlsx
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true, // cần bytes để parse ngay, không đọc từ path
    );

    // Người dùng huỷ chọn file
    if (result == null || result.files.isEmpty) return null;

    final bytes = result.files.first.bytes;
    if (bytes == null) throw Exception('Không thể đọc nội dung file');

    return _parseColumnFromBytes(
      bytes,
      acceptedHeaders: const {'MSSV', 'MA SV', 'MÃ SV', 'MASV', 'STUDENT ID'},
      missingColumnMessage:
          'Không tìm thấy cột MSSV trong file. '
          'Vui lòng kiểm tra file danh sách sinh viên.',
      emptyMessage: 'Không tìm thấy MSSV nào trong file.',
    );
  }

  /* _parseColumnFromBytes: parse bytes của file xlsx, tìm cột theo header và extract giá trị. */
  List<String> _parseColumnFromBytes(
    List<int> bytes, {
    required Set<String> acceptedHeaders,
    required String missingColumnMessage,
    required String emptyMessage,
  }) {
    final Excel excel;
    try {
      excel = Excel.decodeBytes(bytes);
    } catch (_) {
      throw Exception(
        'File Excel không hợp lệ. Vui lòng chọn file .xlsx khác.',
      );
    }

    if (excel.tables.isEmpty) {
      throw Exception('File Excel không có sheet dữ liệu.');
    }

    // Lấy sheet đầu tiên — file danh sách sinh viên chỉ có 1 sheet
    final sheetName = excel.tables.keys.first;
    final sheet = excel.tables[sheetName]!;

    // Tìm index của cột cần đọc trong hàng header
    int? columnIndex;
    int? headerRowIndex;

    for (int r = 0; r < sheet.maxRows; r++) {
      final row = sheet.row(r);
      for (int c = 0; c < row.length; c++) {
        final cellValue = _normalizeHeader(row[c]?.value?.toString());
        if (acceptedHeaders.contains(cellValue)) {
          columnIndex = c;
          headerRowIndex = r;
          break;
        }
      }
      if (columnIndex != null) break;
    }

    if (columnIndex == null || headerRowIndex == null) {
      throw Exception(missingColumnMessage);
    }

    final values = <String>[];

    // Đọc tất cả hàng sau header row
    for (int r = headerRowIndex + 1; r < sheet.maxRows; r++) {
      final row = sheet.row(r);
      if (columnIndex >= row.length) continue;

      final cellValue = row[columnIndex]?.value;
      if (cellValue == null) continue;

      final value = _cellToText(cellValue);
      if (value != null && value.isNotEmpty) values.add(value);
    }

    if (values.isEmpty) {
      throw Exception(emptyMessage);
    }

    // Loại trùng và trả về (LinkedHashSet giữ thứ tự chèn)
    return values.toSet().toList();
  }

  String? _cellToText(dynamic value) {
    if (value == null) return null;
    if (value is DoubleCellValue) return _trimNumber(value.value);
    if (value is IntCellValue) return value.value.toString();
    final raw = value.toString().trim();
    return raw.isEmpty ? null : raw;
  }

  String _trimNumber(double value) {
    if (value == value.truncateToDouble()) return value.toInt().toString();
    return value.toString();
  }

  String _normalizeHeader(String? value) {
    return value?.trim().toUpperCase() ?? '';
  }
}
