import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/paging.dart';
import '../models/topic_model.dart';
import '../models/topic_attachment_model.dart';

class TopicService {
  TopicService._();
  static final TopicService instance = TopicService._();

  // REST methods

  Future<TopicModel?> getTopicRest(String id) async {
    try {
      final response = await ApiClient.instance.get(ApiEndpoints.topicById(id));
      return _fromJson(response.data['data']);
    } catch (_) {
      return null;
    }
  }

  Future<PageResponse<TopicModel>> getTopicsByCourseRest(
    String courseId, {
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.courseTopics(courseId),
      queryParameters: {
        if (status != null) 'status': _statusToBackend(status),
        'page': page,
        'size': size,
      },
    );
    return PageResponse.fromJson(
      response.data['data'],
      (e) => _fromJson(e as Map<String, dynamic>),
    );
  }

  Future<String> createTopicRest(String courseId, TopicModel topic) async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.topicCreate(courseId),
      data: _toJson(topic),
    );
    return (response.data['data'])['id'].toString();
  }

  Future<void> updateTopicRest(TopicModel topic) async {
    await ApiClient.instance.patch(
      ApiEndpoints.topicById(topic.id),
      data: _toJson(topic),
    );
  }

  Future<void> deleteTopicRest(String id, {String? cancellationReason}) async {
    final reason = cancellationReason?.trim();
    await ApiClient.instance.delete(
      ApiEndpoints.topicById(id),
      queryParameters: {
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
  }

  Future<void> approveTopicRest(String topicId) async {
    await ApiClient.instance.patch(ApiEndpoints.topicApprove(topicId));
  }

  Future<void> rejectTopicRest(String topicId, String reason) async {
    await ApiClient.instance.patch(
      ApiEndpoints.topicReject(topicId),
      data: {'reason': reason},
    );
  }

  Future<void> createAttachmentMetadata({
    required String topicId,
    required String fileName,
    required String downloadUrl,
    required String storagePath,
    required String fileType,
    required int sizeBytes,
  }) async {
    await ApiClient.instance.post(
      ApiEndpoints.topicAttachmentMetadata(topicId),
      data: {
        'fileName': fileName,
        'downloadUrl': downloadUrl,
        'storagePath': storagePath,
        'fileType': fileType,
        'sizeBytes': sizeBytes,
      },
    );
  }

  Future<void> deleteAttachmentMetadata(String attachmentId) async {
    await ApiClient.instance.delete(
      ApiEndpoints.topicAttachmentById(attachmentId),
    );
  }

  TopicModel _fromJson(Map<String, dynamic> data) {
    return TopicModel.full(
      id: data['id']?.toString() ?? '',
      courseId: data['courseId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      technologies: List<String>.from(data['technologies'] ?? []),
      difficulty: data['difficulty'] ?? 'medium',
      maxGroups: (data['maxGroups'] as num?)?.toInt() ?? 3,
      currentGroups: (data['currentGroups'] as num?)?.toInt() ?? 0,
      lecturerId: data['lecturerId'] ?? '',
      isCustom: data['isCustom'] ?? false,
      proposedBy: data['proposedBy'] ?? '',
      status: _statusFromBackend(data['status'] ?? 'approved'),
      proposingGroupId: data['proposingGroupId'] ?? '',
      proposingGroupName: data['proposingGroupName'] ?? '',
      attachments: (data['attachments'] as List? ?? [])
          .map(
            (e) => TopicAttachmentModel.fromRestJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> _toJson(TopicModel topic) => {
    'courseId': topic.courseId,
    'title': topic.title,
    'description': topic.description,
    'technologies': topic.technologies,
    'difficulty': topic.difficulty,
    'maxGroups': topic.maxGroups,
    'lecturerId': topic.lecturerId,
    'proposingGroupId': topic.proposingGroupId.isEmpty
        ? null
        : topic.proposingGroupId,
  };

  String _statusFromBackend(String value) {
    return switch (value) {
      'approved' => 'available',
      _ => value,
    };
  }

  String _statusToBackend(String value) {
    return switch (value) {
      'available' => 'approved',
      _ => value,
    };
  }
}
