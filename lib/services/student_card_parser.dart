import '../models/student_card_data.dart';

// StudentCardParser: trích xuất thông tin từ văn bản OCR thẻ sinh viên
// Trường ĐH Công Thương TP.HCM — layout: Tên (đỏ), Ngày sinh, Ngành, Khoá học, Barcode MSSV
class StudentCardParser {
  StudentCardParser._();

  // parse: điểm vào chính — nhận toàn bộ văn bản OCR và tùy chọn giá trị barcode
  // barcodeValue: nếu có, ưu tiên dùng làm MSSV thay vì regex từ OCR
  static StudentCardData parse(String ocrText, {String? barcodeValue}) {
    final mssv = barcodeValue ?? extractMSSV(ocrText) ?? '';
    final name = extractName(ocrText) ?? '';
    final dob = extractDOB(ocrText) ?? '';
    final faculty = extractFaculty(ocrText) ?? '';
    final academicYear =
        extractAcademicYear(ocrText) ?? (mssv.isNotEmpty ? calculateAcademicYear(mssv) : '');

    return StudentCardData(
      name: name,
      mssv: mssv,
      dateOfBirth: dob,
      faculty: faculty,
      academicYear: academicYear,
    );
  }

  // extractMSSV: tìm chuỗi đúng 10 chữ số trong văn bản OCR
  static String? extractMSSV(String text) {
    final match = RegExp(r'\b(\d{10})\b').firstMatch(text);
    return match?.group(1);
  }

  // extractName: tìm dòng tên sau nhãn "THẺ SINH VIÊN" và trước "Ngày sinh:"
  // Tên in màu đỏ trên thẻ — OCR thường nhận ra là dòng chữ in hoa không có dấu chấm câu
  static String? extractName(String text) {
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    // Tìm vị trí dòng chứa "THẺ SINH VIÊN"
    int markerIdx = -1;
    for (int i = 0; i < lines.length; i++) {
      if (_normalize(lines[i]).contains('the sinh vien')) {
        markerIdx = i;
        break;
      }
    }

    // Tìm dòng tên: sau marker, trước dòng có dấu ":" hoặc chứa chữ số
    final searchFrom = markerIdx >= 0 ? markerIdx + 1 : 0;
    for (int i = searchFrom; i < lines.length && i < searchFrom + 5; i++) {
      final line = lines[i];
      // Bỏ qua dòng có số, dấu ":", hoặc quá ngắn
      if (line.contains(':') || RegExp(r'\d').hasMatch(line) || line.length < 3) continue;
      // Bỏ qua các nhãn cố định của trường
      final norm = _normalize(line);
      if (norm.contains('cong thuong') || norm.contains('bo cong') || norm.contains('dai hoc')) {
        continue;
      }
      if (line.length >= 3 && line.length <= 60) return line;
    }
    return null;
  }

  // extractDOB: tìm ngày sinh sau nhãn "Ngày sinh:"
  static String? extractDOB(String text) {
    // Tìm pattern ngày tháng năm kèm nhãn
    final labelMatch = RegExp(
      r'ng[àa]y\s+sinh\s*[:\s]\s*(\d{1,2}[/.\-]\d{1,2}[/.\-]\d{4})',
      caseSensitive: false,
    ).firstMatch(text);
    if (labelMatch != null) return _normalizeDOB(labelMatch.group(1)!);

    // Fallback: tìm pattern ngày tháng năm bất kỳ
    final anyMatch = RegExp(r'\b(\d{2}[/.\-]\d{2}[/.\-]\d{4})\b').firstMatch(text);
    if (anyMatch != null) return _normalizeDOB(anyMatch.group(1)!);

    return null;
  }

  // extractFaculty: tìm ngành học sau nhãn "Ngành:"
  static String? extractFaculty(String text) {
    final match = RegExp(
      r'ng[àa]nh\s*[:\s]\s*(.+)',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return null;
    final value = match.group(1)?.trim() ?? '';
    // Bỏ các ký tự thừa ở cuối (dòng tiếp theo OCR có thể bị merge)
    return value.split('\n').first.trim().isNotEmpty ? value.split('\n').first.trim() : null;
  }

  // extractAcademicYear: tìm niên khóa sau nhãn "Khoá học:"
  static String? extractAcademicYear(String text) {
    final match = RegExp(
      r'kh[oó]a\s+h[oọ]c\s*[:\s]\s*(\d{4}\s*[-–]\s*\d{4})',
      caseSensitive: false,
    ).firstMatch(text);
    if (match != null) return _normalizeAcademicYear(match.group(1)!);

    // Fallback: tìm pattern "YYYY - YYYY" bất kỳ
    final anyMatch = RegExp(r'\b(\d{4})\s*[-–]\s*(\d{4})\b').firstMatch(text);
    if (anyMatch != null) return '${anyMatch.group(1)} - ${anyMatch.group(2)}';

    return null;
  }

  // calculateAcademicYear: tính niên khóa từ MSSV khi OCR không tìm được
  // MSSV format tại ĐH Công Thương: bắt đầu bằng năm nhập học (2 hoặc 4 số đầu)
  static String calculateAcademicYear(String mssv) {
    if (mssv.length < 4) return '';
    // Thử 4 số đầu là năm nhập học
    final fourDigit = int.tryParse(mssv.substring(0, 4));
    if (fourDigit != null && fourDigit >= 1990 && fourDigit <= 2099) {
      return '$fourDigit - ${fourDigit + 4}';
    }
    // Thử 2 số đầu dạng "20YY"
    final twoDigit = int.tryParse('20${mssv.substring(0, 2)}');
    if (twoDigit != null && twoDigit >= 2000 && twoDigit <= 2099) {
      return '$twoDigit - ${twoDigit + 4}';
    }
    return '';
  }

  // _normalizeDOB: chuẩn hóa ngày sinh về dd/MM/yyyy
  static String _normalizeDOB(String raw) =>
      raw.replaceAll(RegExp(r'[.\-]'), '/');

  // _normalizeAcademicYear: chuẩn hóa niên khóa về "YYYY - YYYY"
  static String _normalizeAcademicYear(String raw) {
    final match = RegExp(r'(\d{4})\s*[-–]\s*(\d{4})').firstMatch(raw);
    if (match == null) return raw;
    return '${match.group(1)} - ${match.group(2)}';
  }

  // _normalize: bỏ dấu tiếng Việt để so sánh không phân biệt dấu
  static String _normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[àáâãäå]'), 'a')
        .replaceAll(RegExp(r'[èéêë]'), 'e')
        .replaceAll(RegExp(r'[ìíîï]'), 'i')
        .replaceAll(RegExp(r'[òóôõö]'), 'o')
        .replaceAll(RegExp(r'[ùúûü]'), 'u')
        .replaceAll(RegExp(r'[ýÿ]'), 'y')
        .replaceAll(RegExp(r'[đ]'), 'd')
        .replaceAll(RegExp(r'[ắặầấẩẫậằảãạăâ]'), 'a')
        .replaceAll(RegExp(r'[ếệềểễẹẻẽêéè]'), 'e')
        .replaceAll(RegExp(r'[ịỉĩíì]'), 'i')
        .replaceAll(RegExp(r'[ợọỏỗổộồốơớờởỡ]'), 'o')
        .replaceAll(RegExp(r'[ựụủũúùưứừửữ]'), 'u')
        .replaceAll(RegExp(r'[ỳỷỹýỵ]'), 'y');
  }
}
