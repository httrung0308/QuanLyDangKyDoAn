import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/peer_review_model.dart';

class PeerReviewStats {
  final double avgContribution;
  final double avgCooperation;
  final double avgPunctuality;
  final int totalReviews;

  PeerReviewStats({
    required this.avgContribution,
    required this.avgCooperation,
    required this.avgPunctuality,
    required this.totalReviews,
  });

  double get overallAverage =>
      (avgContribution + avgCooperation + avgPunctuality) / 3.0;
}

class PeerReviewService {
  PeerReviewService._();
  static final PeerReviewService instance = PeerReviewService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collection = 'peerReviews';

  Future<void> submitReview(PeerReviewModel review) async {
    await submitReviewRest(review);
  }

  Future<void> submitBatchReviews(List<PeerReviewModel> reviews) async {
    await submitBatchReviewsRest(reviews);
  }

  Future<List<PeerReviewModel>> getReviewsForGroup(String groupId) {
    return getReviewsForGroupRest(groupId);
  }

  Future<List<PeerReviewModel>> getReviewsForReviewee(
    String groupId,
    String revieweeId,
  ) {
    return getReviewsForRevieweeRest(groupId, revieweeId);
  }

  Future<bool> hasSubmittedReview(String groupId, String reviewerId) async {
    return hasSubmittedReviewRest(groupId);
  }

  Future<List<PeerReviewModel>> getMySubmittedReviews(
    String groupId,
    String reviewerId,
  ) {
    return getMySubmittedReviewsRest(groupId);
  }

  // ─── Firestore methods (legacy only) ───────────────────────────────

  Future<void> submitReviewInFirestore(PeerReviewModel review) async {
    final data = review.toFirestore();
    data['createdAt'] = FieldValue.serverTimestamp();
    await _db.collection(_collection).add(data);
  }

  Future<void> submitBatchReviewsInFirestore(
    List<PeerReviewModel> reviews,
  ) async {
    final batch = _db.batch();
    for (final review in reviews) {
      final docRef = _db.collection(_collection).doc();
      final data = review.toFirestore();
      data['createdAt'] = FieldValue.serverTimestamp();
      batch.set(docRef, data);
    }
    await batch.commit();
  }

  Future<List<PeerReviewModel>> getReviewsForGroupFromFirestore(
    String groupId,
  ) async {
    final snapshot = await _db
        .collection(_collection)
        .where('groupId', isEqualTo: groupId)
        .get();
    return snapshot.docs
        .map((doc) => PeerReviewModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<List<PeerReviewModel>> getReviewsForRevieweeFromFirestore(
    String groupId,
    String revieweeId,
  ) async {
    final snapshot = await _db
        .collection(_collection)
        .where('groupId', isEqualTo: groupId)
        .where('revieweeId', isEqualTo: revieweeId)
        .get();
    return snapshot.docs
        .map((doc) => PeerReviewModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<bool> hasSubmittedReviewInFirestore(
    String groupId,
    String reviewerId,
  ) async {
    final snapshot = await _db
        .collection(_collection)
        .where('groupId', isEqualTo: groupId)
        .where('reviewerId', isEqualTo: reviewerId)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  Future<List<PeerReviewModel>> getMySubmittedReviewsFromFirestore(
    String groupId,
    String reviewerId,
  ) async {
    final snapshot = await _db
        .collection(_collection)
        .where('groupId', isEqualTo: groupId)
        .where('reviewerId', isEqualTo: reviewerId)
        .get();
    return snapshot.docs
        .map((doc) => PeerReviewModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<PeerReviewStats> calculateGroupStats(String groupId) async {
    final reviews = await getReviewsForGroup(groupId);
    if (reviews.isEmpty) {
      return PeerReviewStats(
        avgContribution: 0,
        avgCooperation: 0,
        avgPunctuality: 0,
        totalReviews: 0,
      );
    }

    double totalContribution = 0;
    double totalCooperation = 0;
    double totalPunctuality = 0;

    for (final review in reviews) {
      totalContribution += review.contribution;
      totalCooperation += review.cooperation;
      totalPunctuality += review.punctuality;
    }

    final count = reviews.length;
    return PeerReviewStats(
      avgContribution: totalContribution / count,
      avgCooperation: totalCooperation / count,
      avgPunctuality: totalPunctuality / count,
      totalReviews: count,
    );
  }

  Future<Map<String, List<PeerReviewModel>>> getReviewsGroupedByReviewee(
    String groupId,
  ) async {
    final reviews = await getReviewsForGroup(groupId);
    final Map<String, List<PeerReviewModel>> grouped = {};
    for (final review in reviews) {
      grouped.putIfAbsent(review.revieweeId, () => []).add(review);
    }
    return grouped;
  }

  // ─── REST methods ─────────────────────────────────────────────────

  Future<void> submitReviewRest(PeerReviewModel review) async {
    await ApiClient.instance.post(
      ApiEndpoints.peerReviews,
      data: _toJson(review),
    );
  }

  Future<void> submitBatchReviewsRest(List<PeerReviewModel> reviews) async {
    await ApiClient.instance.post(
      ApiEndpoints.peerReviewsBatch(),
      data: {'reviews': reviews.map(_toJson).toList()},
    );
  }

  Future<List<PeerReviewModel>> getReviewsForGroupRest(
    String groupId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.peerReviewsByGroup(groupId),
    );
    final data = response.data['data'] as List? ?? [];
    return data.map((e) => _fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<PeerReviewModel>> getReviewsForRevieweeRest(
    String groupId,
    String revieweeId, {
    int page = 0,
    int size = 20,
  }) async {
    final reviews = await getReviewsForGroupRest(
      groupId,
      page: page,
      size: size,
    );
    return reviews.where((review) => review.revieweeId == revieweeId).toList();
  }

  Future<bool> hasSubmittedReviewRest(String groupId) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.peerReviewsSubmitted(groupId),
    );
    return response.data['data'] == true;
  }

  Future<List<PeerReviewModel>> getMySubmittedReviewsRest(
    String groupId,
  ) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.peerReviewsSubmittedMine(groupId),
    );
    final data = response.data['data'] as List? ?? [];
    return data.map((e) => _fromJson(e as Map<String, dynamic>)).toList();
  }

  PeerReviewModel _fromJson(Map<String, dynamic> data) {
    DateTime? createdAt;
    if (data['createdAt'] is String) {
      createdAt = DateTime.tryParse(data['createdAt'] as String);
    } else if (data['createdAt'] is DateTime) {
      createdAt = data['createdAt'] as DateTime;
    }

    return PeerReviewModel.full(
      id: data['id']?.toString() ?? '',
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

  Map<String, dynamic> _toJson(PeerReviewModel review) => {
    'groupId': review.groupId,
    'revieweeId': review.revieweeId,
    'contribution': review.contribution,
    'cooperation': review.cooperation,
    'punctuality': review.punctuality,
    'comment': review.comment,
    'anonymous': true,
  };
}
