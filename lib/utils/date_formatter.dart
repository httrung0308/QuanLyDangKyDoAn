import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// Định dạng ngày giờ từ Firestore Timestamp hoặc String
// Trả về chuỗi dạng "dd-MM-yyyy HH:mm" hoặc '' nếu null
String formatTimestamp(dynamic value) {
  if (value == null) return '';
  DateTime? dt;
  if (value is Timestamp) {
    dt = value.toDate();
  } else if (value is String && value.isNotEmpty) {
    dt = DateTime.tryParse(value);
    if (dt == null) return _normalizeFormattedDate(value);
  }
  if (dt == null) return '';
  return DateFormat('dd-MM-yyyy HH:mm').format(dt.toLocal());
}

String _normalizeFormattedDate(String value) {
  final slashFormat = RegExp(r'^\d{2}/\d{2}/\d{4} \d{2}:\d{2}$');
  final dashFormat = RegExp(r'^\d{2}-\d{2}-\d{4} \d{2}:\d{2}$');

  if (slashFormat.hasMatch(value)) return value.replaceAll('/', '-');
  if (dashFormat.hasMatch(value)) return value;
  return value;
}
