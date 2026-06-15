import 'package:cloud_firestore/cloud_firestore.dart';

/* PeerReviewModel: class đại diện cho đánh giá đồng nghiệp (peer review).
   Trong mỗi nhóm, các thành viên đánh giá nhau theo 3 tiêu chí:
   - contribution (đóng góp): làm được bao nhiêu phần việc
   - cooperation (hợp tác): tinh thần làm việc nhóm
   - punctuality (đúng giờ): hoàn thành đúng deadline
   Thang điểm 1-5 cho từng tiêu chí. */

// PeerReviewCriteria: enum cho 3 tiêu chí đánh giá
enum PeerReviewCriteria {
  contribution,
  cooperation,
  punctuality;

  String get label {
    switch (this) {
      case PeerReviewCriteria.contribution:
        return 'Đóng góp';
      case PeerReviewCriteria.cooperation:
        return 'Hợp tác';
      case PeerReviewCriteria.punctuality:
        return 'Đúng giờ';
    }
  }

  String get fieldName => name;
}

class PeerReviewModel {
  // Private fields
  String _id;
  String _groupId;
  String _courseId;
  String _reviewerId;
  String _revieweeId;
  int _contribution;
  int _cooperation;
  int _punctuality;
  String _comment;
  DateTime _createdAt;

  PeerReviewModel()
    : _id = '',
      _groupId = '',
      _courseId = '',
      _reviewerId = '',
      _revieweeId = '',
      _contribution = 3,
      _cooperation = 3,
      _punctuality = 3,
      _comment = '',
      _createdAt = DateTime.now();

  PeerReviewModel.full({
    required String id,
    required String groupId,
    required String courseId,
    required String reviewerId,
    required String revieweeId,
    int contribution = 3,
    int cooperation = 3,
    int punctuality = 3,
    String comment = '',
    DateTime? createdAt,
  }) : _id = id,
       _groupId = groupId,
       _courseId = courseId,
       _reviewerId = reviewerId,
       _revieweeId = revieweeId,
       _contribution = contribution.clamp(1, 5),
       _cooperation = cooperation.clamp(1, 5),
       _punctuality = punctuality.clamp(1, 5),
       _comment = comment,
       _createdAt = createdAt ?? DateTime.now();

  // Getters
  String get id => _id;
  String get groupId => _groupId;
  String get courseId => _courseId;
  String get reviewerId => _reviewerId;
  String get revieweeId => _revieweeId;
  int get contribution => _contribution;
  int get cooperation => _cooperation;
  int get punctuality => _punctuality;
  String get comment => _comment;
  DateTime get createdAt => _createdAt;

  double get averageScore =>
      (_contribution + _cooperation + _punctuality) / 3.0;

  set contribution(int value) => _contribution = value.clamp(1, 5);
  set cooperation(int value) => _cooperation = value.clamp(1, 5);
  set punctuality(int value) => _punctuality = value.clamp(1, 5);
  set comment(String value) => _comment = value;

  static PeerReviewModel fromFirestore(Map<String, dynamic> data, String id) {
    DateTime createdAt;
    final createdAtField = data['createdAt'];
    if (createdAtField is DateTime) {
      createdAt = createdAtField;
    } else if (createdAtField is Timestamp) {
      createdAt = createdAtField.toDate();
    } else {
      createdAt = DateTime.now();
    }

    return PeerReviewModel.full(
      id: id,
      groupId: data['groupId'] ?? '',
      courseId: data['courseId'] ?? '',
      reviewerId: data['reviewerId'] ?? '',
      revieweeId: data['revieweeId'] ?? '',
      contribution: (data['contribution'] as num?)?.toInt() ?? 3,
      cooperation: (data['cooperation'] as num?)?.toInt() ?? 3,
      punctuality: (data['punctuality'] as num?)?.toInt() ?? 3,
      comment: data['comment'] ?? '',
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'groupId': _groupId,
    'courseId': _courseId,
    'reviewerId': _reviewerId,
    'revieweeId': _revieweeId,
    'contribution': _contribution,
    'cooperation': _cooperation,
    'punctuality': _punctuality,
    'comment': _comment,
    'createdAt': Timestamp.fromDate(_createdAt),
  };

  PeerReviewModel copyWith({
    String? id,
    String? groupId,
    String? courseId,
    String? reviewerId,
    String? revieweeId,
    int? contribution,
    int? cooperation,
    int? punctuality,
    String? comment,
    DateTime? createdAt,
  }) {
    return PeerReviewModel.full(
      id: id ?? _id,
      groupId: groupId ?? _groupId,
      courseId: courseId ?? _courseId,
      reviewerId: reviewerId ?? _reviewerId,
      revieweeId: revieweeId ?? _revieweeId,
      contribution: contribution ?? _contribution,
      cooperation: cooperation ?? _cooperation,
      punctuality: punctuality ?? _punctuality,
      comment: comment ?? _comment,
      createdAt: createdAt ?? _createdAt,
    );
  }

  @override
  String toString() =>
      'PeerReviewModel(id: $_id, reviewerId: $_reviewerId, revieweeId: $_revieweeId, avg: ${averageScore.toStringAsFixed(1)})';
}
