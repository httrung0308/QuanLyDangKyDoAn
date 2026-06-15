import 'package:flutter/widgets.dart';
import '../models/course_model.dart';
import '../services/course_service.dart';

// CourseProvider: quản lý trạng thái danh sách môn học toàn app
// Theo cùng pattern ChangeNotifier như UserProvider
class CourseProvider extends ChangeNotifier {
  List<CourseModel> _courses = [];
  bool _isLoading = false;
  String? _error;

  List<CourseModel> get courses => List.unmodifiable(_courses);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // load: backend tự lọc danh sách môn học theo role hiện tại:
  // admin thấy tất cả, giảng viên thấy môn được assign, sinh viên thấy lớp được enroll.
  Future<void> load({String? mssv}) async {
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      _courses = await CourseService.instance.getCourses(mssv: mssv);
    } catch (e) {
      _error = 'Không thể tải danh sách môn học';
    }
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // sync: pull-to-refresh - fetch fresh role-filtered data from backend
  Future<void> sync({String? mssv}) async {
    try {
      _courses = await CourseService.instance.getCourses(mssv: mssv);
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    } catch (e) {
      debugPrint('[CourseProvider] sync error: $e');
    }
  }

  // getCourse: lấy môn học theo id từ danh sách đã được backend lọc theo role
  CourseModel? getCourse(String id) {
    try {
      return _courses.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
