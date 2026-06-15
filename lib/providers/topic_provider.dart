import 'package:flutter/widgets.dart';
import '../models/topic_model.dart';
import '../services/course_service.dart';

// TopicProvider: quản lý danh sách đề tài của một môn học
// Được tạo mới mỗi khi vào màn hình chi tiết môn học
class TopicProvider extends ChangeNotifier {
  bool _disposed = false;
  List<TopicModel> _topics = [];
  bool _isLoading = false;
  String? _error;

  List<TopicModel> get topics => List.unmodifiable(_topics);
  bool get isLoading => _isLoading;
  String? get error => _error;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // load: tải danh sách đề tài theo courseId từ Firestore
  Future<void> load(String courseId) async {
    if (_disposed) return;
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      _topics = await CourseService.instance.getTopics(courseId);
    } catch (e) {
      _error = 'Không thể tải danh sách đề tài';
    }
    if (_disposed) return;
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // reload: tải lại đề tài của môn học hiện tại
  Future<void> reload(String courseId) => load(courseId);
}