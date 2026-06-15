import 'package:flutter/widgets.dart';
import '../models/topic_model.dart';
import '../services/course_service.dart';

// TopicProposalProvider: quản lý danh sách đề tài đề xuất chờ duyệt của giảng viên
class TopicProposalProvider extends ChangeNotifier {
  bool _disposed = false;
  List<TopicModel> _proposals = [];
  bool _isLoading = false;
  String? _error;

  List<TopicModel> get proposals => List.unmodifiable(_proposals);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Lọc theo trạng thái
  List<TopicModel> get pending =>
      _proposals.where((t) => t.status == 'pending').toList();
  List<TopicModel> get approved =>
      _proposals.where((t) => t.status == 'available').toList();
  List<TopicModel> get rejected =>
      _proposals.where((t) => t.status == 'rejected').toList();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // load: tải danh sách đề tài đề xuất theo lecturerId
  Future<void> load(String lecturerId) async {
    if (_disposed) return;
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
    try {
      _proposals = await CourseService.instance.getPendingTopicProposals(
        lecturerId,
      );
    } catch (e) {
      _error = 'Không thể tải danh sách đề tài đề xuất';
    }
    if (_disposed) return;
    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // reload: tải lại danh sách
  Future<void> reload(String lecturerId) => load(lecturerId);

  // approve: duyệt đề tài
  Future<void> approve(String topicId) async {
    await CourseService.instance.approveTopic(topicId);
    // Cập nhật local state
    final index = _proposals.indexWhere((t) => t.id == topicId);
    if (index != -1) {
      _proposals[index] = TopicModel.full(
        id: _proposals[index].id,
        courseId: _proposals[index].courseId,
        title: _proposals[index].title,
        description: _proposals[index].description,
        technologies: _proposals[index].technologies,
        difficulty: _proposals[index].difficulty,
        maxGroups: _proposals[index].maxGroups,
        currentGroups: _proposals[index].proposingGroupId.isEmpty
            ? _proposals[index].currentGroups
            : _proposals[index].currentGroups + 1,
        lecturerId: _proposals[index].lecturerId,
        isCustom: _proposals[index].isCustom,
        status: 'available',
        proposingGroupId: _proposals[index].proposingGroupId,
        proposingGroupName: _proposals[index].proposingGroupName,
      );
      notifyListeners();
    }
  }

  // reject: từ chối đề tài
  Future<void> reject(String topicId, String reason) async {
    await CourseService.instance.rejectTopic(topicId, reason);
    _proposals.removeWhere((t) => t.id == topicId);
    notifyListeners();
  }
}
