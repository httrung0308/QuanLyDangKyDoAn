import 'package:flutter/widgets.dart';
import '../models/peer_review_model.dart';
import '../services/peer_review_service.dart';

// GroupMemberReview: lưu thông tin thành viên và điểm đánh giá của họ
class GroupMemberReview {
  final String revieweeId;
  final String displayName;
  int contribution;
  int cooperation;
  int punctuality;
  String comment;

  GroupMemberReview({
    required this.revieweeId,
    this.displayName = '',
    this.contribution = 3,
    this.cooperation = 3,
    this.punctuality = 3,
    this.comment = '',
  });
}

// PeerReviewProvider: quản lý trạng thái đánh giá đồng nghiệp
class PeerReviewProvider extends ChangeNotifier {
  final PeerReviewService _service = PeerReviewService.instance;

  // State
  bool _isLoading = false;
  bool _hasSubmitted = false;
  String? _error;
  List<PeerReviewModel> _groupReviews = [];
  List<PeerReviewModel> _mySubmittedReviews = [];
  PeerReviewStats? _groupStats;
  Map<String, List<PeerReviewModel>> _reviewsByReviewee = {};

  // Getters
  bool get isLoading => _isLoading;
  bool get hasSubmitted => _hasSubmitted;
  String? get error => _error;
  List<PeerReviewModel> get groupReviews => List.unmodifiable(_groupReviews);
  List<PeerReviewModel> get mySubmittedReviews =>
      List.unmodifiable(_mySubmittedReviews);
  PeerReviewStats? get groupStats => _groupStats;
  Map<String, List<PeerReviewModel>> get reviewsByReviewee =>
      Map.unmodifiable(_reviewsByReviewee);

  // loadMyReviewStatus: kiểm tra xem user đã gửi đánh giá chưa
  Future<void> loadMyReviewStatus(String groupId, String userId) async {
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());

    try {
      _hasSubmitted = await _service.hasSubmittedReview(groupId, userId);
      _mySubmittedReviews = _hasSubmitted
          ? await _service.getMySubmittedReviews(groupId, userId)
          : [];
    } catch (e) {
      _error = 'Không thể kiểm tra trạng thái đánh giá';
      debugPrint('[PeerReviewProvider] loadMyReviewStatus error: $e');
    }

    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // submitReviews: gửi đánh giá cho tất cả thành viên trong nhóm
  Future<bool> submitReviews({
    required String groupId,
    required String courseId,
    required String reviewerId,
    required List<GroupMemberReview> memberReviews,
  }) async {
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());

    try {
      final reviews = memberReviews.map((m) {
        return PeerReviewModel.full(
          id: '', // Firestore auto-generate
          groupId: groupId,
          courseId: courseId,
          reviewerId: reviewerId,
          revieweeId: m.revieweeId,
          contribution: m.contribution,
          cooperation: m.cooperation,
          punctuality: m.punctuality,
          comment: m.comment,
          createdAt: DateTime.now(),
        );
      }).toList();

      await _service.submitBatchReviews(reviews);
      _hasSubmitted = true;
      _mySubmittedReviews = reviews;
      _isLoading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return true;
    } catch (e) {
      _error = 'Không thể gửi đánh giá';
      debugPrint('[PeerReviewProvider] submitReviews error: $e');
      _isLoading = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return false;
    }
  }

  // loadGroupReviews: tải tất cả đánh giá trong nhóm (cho giảng viên)
  Future<void> loadGroupReviews(String groupId) async {
    _isLoading = true;
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());

    try {
      _groupReviews = await _service.getReviewsForGroup(groupId);
      _groupStats = await _service.calculateGroupStats(groupId);
      _reviewsByReviewee = await _service.getReviewsGroupedByReviewee(groupId);
    } catch (e) {
      _error = 'Không thể tải đánh giá nhóm';
      debugPrint('[PeerReviewProvider] loadGroupReviews error: $e');
    }

    _isLoading = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // clearError: xóa thông báo lỗi
  void clearError() {
    _error = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }
}
