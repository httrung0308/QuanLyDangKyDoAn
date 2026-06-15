import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/api/paging.dart';
import '../models/course_milestone_model.dart';
import '../models/course_model.dart';
import '../models/topic_model.dart';
import '../models/user_model.dart';
import 'group_service.dart';
import 'notification_service.dart';
import 'registration_service.dart';
import 'topic_service.dart';
import 'user_service.dart';

class CourseService {
  CourseService._();
  static final CourseService instance = CourseService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _courses = 'courses';
  static const String _topics = 'topics';

  // ─── REST methods ─────────────────────────────────────────────────

  Future<PageResponse<CourseModel>> getCoursesRest({
    String? mssv,
    String? semester,
    String? academicYear,
    int page = 0,
    int size = 20,
  }) async {
    final query = <String, dynamic>{
      if (mssv != null && mssv.isNotEmpty) 'mssv': mssv,
      'page': page,
      'size': size,
    };
    if (semester != null) query['semester'] = semester;
    if (academicYear != null) query['academicYear'] = academicYear;

    final response = await ApiClient.instance.get(
      ApiEndpoints.courses,
      queryParameters: query,
    );
    return PageResponse.fromJson(
      response.data['data'],
      (e) => _courseFromJson(e as Map<String, dynamic>),
    );
  }

  Future<CourseModel?> getCourseRest(String id) async {
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.courseById(id),
      );
      return _courseFromJson(response.data['data']);
    } catch (_) {
      return null;
    }
  }

  Future<String> createCourseRest(CourseModel course) async {
    final response = await ApiClient.instance.post(
      ApiEndpoints.courses,
      data: _courseToJson(course),
    );
    return (response.data['data'])['id'].toString();
  }

  Future<void> updateCourseRest(CourseModel course) async {
    await ApiClient.instance.patch(
      ApiEndpoints.courseById(course.id),
      data: _courseToJson(course),
    );
  }

  Future<void> updateCourseMilestones(
    String courseId,
    List<CourseMilestoneModel> milestones,
  ) async {
    await ApiClient.instance.patch(
      ApiEndpoints.courseById(courseId),
      data: {'milestones': milestones.map((e) => e.toJson()).toList()},
    );
  }

  Future<void> updateCourseStatus(String courseId, String status) async {
    await ApiClient.instance.patch(
      ApiEndpoints.courseById(courseId),
      data: {'status': _courseStatusToBackend(status)},
    );
  }

  Future<void> deleteCourseRest(String id) async {
    await ApiClient.instance.delete(ApiEndpoints.courseById(id));
  }

  Future<void> updateEnrolledMssvRest(
    String courseId,
    List<String> mssvList,
  ) async {
    await ApiClient.instance.post(
      ApiEndpoints.courseEnrollStudents(courseId),
      data: {'mssvList': mssvList},
    );
  }

  Future<void> updateEnrolledMssv(String courseId, List<String> mssvList) =>
      updateEnrolledMssvRest(courseId, mssvList);

  Future<List<UserModel>> getEnrolledStudentsRest(String courseId) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.courseStudents(courseId),
    );
    final data = response.data['data'];
    if (data is! List) return [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(UserService.instance.fromJson)
        .toList();
  }

  Future<List<UserModel>> getEnrolledStudents(String courseId) =>
      getEnrolledStudentsRest(courseId);

  Future<PageResponse<TopicModel>> getTopicsRest(
    String courseId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await ApiClient.instance.get(
      ApiEndpoints.courseTopics(courseId),
      queryParameters: {'page': page, 'size': size},
    );
    return PageResponse.fromJson(
      response.data['data'],
      (e) => _topicFromJson(e as Map<String, dynamic>),
    );
  }

  // ─── Runtime methods (REST default; Firestore legacy below for optional paths) ─

  Future<List<CourseModel>> getCourses({String? mssv}) async {
    final page = await getCoursesRest(mssv: mssv, size: 100);
    final courses = await Future.wait(
      page.content.map((course) async {
        final detail = await getCourseRest(course.id);
        return detail ?? course;
      }),
    );
    courses.sort((a, b) => a.name.compareTo(b.name));
    return courses;
  }

  Future<CourseModel?> getCourse(String id) => getCourseRest(id);

  Future<String> createCourse(CourseModel course) => createCourseRest(course);

  Future<void> updateCourse(CourseModel course) => updateCourseRest(course);

  Future<void> deleteCourse(String id) => deleteCourseRest(id);

  Future<List<TopicModel>> getTopics(String courseId) async {
    final page = await TopicService.instance.getTopicsByCourseRest(
      courseId,
      size: 100,
    );
    final list = page.content;
    list.sort((a, b) => a.title.compareTo(b.title));
    return list;
  }

  Future<List<TopicModel>> getAvailableTopics(String courseId) async {
    final page = await TopicService.instance.getTopicsByCourseRest(
      courseId,
      status: 'available',
      size: 100,
    );
    final list = page.content.where((topic) => topic.isAvailable).toList();
    list.sort((a, b) => a.title.compareTo(b.title));
    return list;
  }

  Future<TopicModel?> getTopic(String id) =>
      TopicService.instance.getTopicRest(id);

  Future<String> createTopic(TopicModel topic) =>
      TopicService.instance.createTopicRest(topic.courseId, topic);

  Future<void> updateTopic(TopicModel topic) =>
      TopicService.instance.updateTopicRest(topic);

  Future<void> deleteTopic(
    String id, {
    bool notifyGroups = false,
    String? cancellationReason,
  }) => TopicService.instance.deleteTopicRest(
    id,
    cancellationReason: cancellationReason,
  );

  Future<List<TopicModel>> getPendingTopicProposals(String lecturerId) async {
    final courses = await getCourses();
    final requests = <Future<PageResponse<TopicModel>>>[];
    for (final course in courses) {
      for (final status in const ['pending', 'available', 'rejected']) {
        requests.add(
          TopicService.instance.getTopicsByCourseRest(
            course.id,
            status: status,
            size: 100,
          ),
        );
      }
    }
    final pages = await Future.wait(requests);
    final list = pages
        .expand((page) => page.content)
        .where((topic) => topic.isCustom && topic.lecturerId == lecturerId)
        .toList();
    final unique = <String, TopicModel>{
      for (final topic in list) topic.id: topic,
    }.values.toList();
    unique.sort((a, b) => b.title.compareTo(a.title));
    return unique;
  }

  Future<List<TopicModel>> getPendingTopicProposalsFromCourse(
    String courseId,
  ) async {
    final page = await TopicService.instance.getTopicsByCourseRest(
      courseId,
      status: 'pending',
      size: 100,
    );
    return page.content.where((topic) => topic.isCustom).toList();
  }

  Future<void> approveTopic(String topicId) =>
      TopicService.instance.approveTopicRest(topicId);

  Future<void> rejectTopic(String topicId, String reason) =>
      TopicService.instance.rejectTopicRest(topicId, reason);

  // ─── Firestore legacy methods (quarantine; not demo runtime) ─────────────

  Future<List<CourseModel>> getCoursesFromFirestore({String? mssv}) async {
    QuerySnapshot<Map<String, dynamic>> snapshot;
    if (mssv != null && mssv.isNotEmpty) {
      snapshot = await _db
          .collection(_courses)
          .where('enrolledMssv', arrayContains: mssv)
          .get();
      final courses = snapshot.docs
          .map((doc) => CourseModel.fromFirestore(doc.data(), doc.id))
          .toList();
      courses.sort((a, b) => a.name.compareTo(b.name));
      return courses;
    }
    snapshot = await _db.collection(_courses).orderBy('name').get();
    return snapshot.docs
        .map((doc) => CourseModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<CourseModel?> getCourseFromFirestore(String id) async {
    final doc = await _db.collection(_courses).doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return CourseModel.fromFirestore(doc.data()!, doc.id);
  }

  Future<String> createCourseInFirestore(CourseModel course) async {
    final data = course.toFirestore();
    data['createdAt'] = FieldValue.serverTimestamp();
    final ref = await _db.collection(_courses).add(data);
    return ref.id;
  }

  Future<void> updateCourseInFirestore(CourseModel course) async {
    await _db.collection(_courses).doc(course.id).update(course.toFirestore());
  }

  Future<void> deleteCourseInFirestore(String id) async {
    await _db.collection(_courses).doc(id).delete();
  }

  Future<List<TopicModel>> getTopicsFromFirestore(String courseId) async {
    final snapshot = await _db
        .collection(_topics)
        .where('courseId', isEqualTo: courseId)
        .get();
    final list = snapshot.docs
        .map((doc) => TopicModel.fromFirestore(doc.data(), doc.id))
        .toList();
    list.sort((a, b) => a.title.compareTo(b.title));
    return list;
  }

  Future<TopicModel?> getTopicFromFirestore(String id) async {
    final doc = await _db.collection(_topics).doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return TopicModel.fromFirestore(doc.data()!, doc.id);
  }

  Future<String> createTopicInFirestore(TopicModel topic) async {
    final data = topic.toFirestore();
    data['createdAt'] = FieldValue.serverTimestamp();
    final ref = await _db.collection(_topics).add(data);
    return ref.id;
  }

  Future<void> updateTopicInFirestore(TopicModel topic) async {
    await _db.collection(_topics).doc(topic.id).update(topic.toFirestore());
  }

  Future<void> deleteTopicInFirestore(
    String id, {
    bool notifyGroups = false,
  }) async {
    if (notifyGroups) {
      final topic = await getTopicFromFirestore(id);
      if (topic == null) return;

      final registrations = await RegistrationService.instance
          .getRegistrationsByTopic(id);
      final allMemberIds = <String>[];

      final approvedRegs = registrations.where((r) => r.isApproved).toList();
      for (final reg in approvedRegs) {
        final group = await GroupService.instance.getGroupById(reg.groupId);
        if (group != null) allMemberIds.addAll(group.memberIds);
      }

      if (topic.isCustom && topic.proposingGroupId.isNotEmpty) {
        final proposingGroup = await GroupService.instance.getGroupById(
          topic.proposingGroupId,
        );
        if (proposingGroup != null) {
          allMemberIds.addAll(proposingGroup.memberIds);
        }
      }

      final uniqueIds = allMemberIds.toSet().toList();
      if (uniqueIds.isNotEmpty) {
        await NotificationService.instance.sendNotificationToManyInFirestore(
          userIds: uniqueIds,
          title: 'Đề tài đã bị hủy',
          body: 'Đề tài "${topic.title}" đã bị giảng viên hủy bỏ.',
          type: 'topic_cancelled',
          referenceId: id,
        );
      }

      for (final reg in approvedRegs) {
        await _db.collection('registrations').doc(reg.id).update({
          'status': 'cancelled',
        });
      }
    }

    await _db.collection(_topics).doc(id).delete();
  }

  Future<List<TopicModel>> getPendingTopicProposalsFromFirestore(
    String lecturerId,
  ) async {
    final snapshot = await _db
        .collection(_topics)
        .where('isCustom', isEqualTo: true)
        .get();
    final list = snapshot.docs
        .map((doc) => TopicModel.fromFirestore(doc.data(), doc.id))
        .toList();
    list.sort((a, b) => b.title.compareTo(a.title));
    return list;
  }

  Future<void> approveTopicInFirestore(String topicId) async {
    final topic = await getTopicFromFirestore(topicId);
    if (topic == null) return;

    await _db.collection(_topics).doc(topicId).update({'status': 'available'});

    if (topic.proposingGroupId.isNotEmpty) {
      final group = await GroupService.instance.getGroupById(
        topic.proposingGroupId,
      );
      if (group != null && group.memberIds.isNotEmpty) {
        await NotificationService.instance.sendNotificationToManyInFirestore(
          userIds: group.memberIds,
          title: 'Đề tài được duyệt',
          body: 'Đề tài "${topic.title}" đã được giảng viên duyệt.',
          type: 'topic_approval',
          referenceId: topicId,
        );
      }
    }
  }

  Future<void> rejectTopicInFirestore(String topicId, String reason) async {
    final topic = await getTopicFromFirestore(topicId);
    if (topic == null) return;

    if (topic.proposingGroupId.isNotEmpty) {
      final group = await GroupService.instance.getGroupById(
        topic.proposingGroupId,
      );
      if (group != null && group.memberIds.isNotEmpty) {
        await NotificationService.instance.sendNotificationToManyInFirestore(
          userIds: group.memberIds,
          title: 'Đề tài bị từ chối',
          body: 'Đề tài "${topic.title}" đã bị từ chối. Lý do: $reason.',
          type: 'topic_rejection',
          referenceId: topicId,
        );
      }
    }

    await _db.collection(_topics).doc(topicId).delete();
  }

  Future<void> updateEnrolledMssvInFirestore(
    String courseId,
    List<String> mssvList,
  ) async {
    await _db.collection(_courses).doc(courseId).update({
      'enrolledMssv': mssvList,
    });
  }

  // ─── Helpers ───────────────────────────────────────────────────────

  CourseModel _courseFromJson(Map<String, dynamic> data) {
    return CourseModel.full(
      id: data['id']?.toString() ?? '',
      name: data['name'] ?? '',
      code: data['code'] ?? '',
      semester: data['semester'] ?? 'HK1',
      academicYear: data['academicYear'] ?? '',
      faculty: data['faculty'] ?? '',
      lecturerIds: List<String>.from(data['lecturerIds'] ?? []),
      minGroupSize: (data['minGroupSize'] as num?)?.toInt() ?? 3,
      maxGroupSize: (data['maxGroupSize'] as num?)?.toInt() ?? 5,
      description: data['description'] ?? '',
      status: _courseStatusFromBackend(data['status'] ?? 'active'),
      allowCustomTopic: data['allowCustomTopic'] ?? false,
      milestones: (data['milestones'] as List? ?? const [])
          .whereType<Map>()
          .map(
            (e) => CourseMilestoneModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      createdAt: _parseDate(data['createdAt']),
      enrolledMssv: List<String>.from(
        data['enrolledMssv'] ?? data['enrolledClasses'] ?? [],
      ),
    );
  }

  Map<String, dynamic> _courseToJson(CourseModel course) => {
    'name': course.name,
    'code': course.code,
    'semester': course.semester,
    'academicYear': course.academicYear,
    'faculty': course.faculty,
    'lecturerIds': course.lecturerIds,
    'minGroupSize': course.minGroupSize,
    'maxGroupSize': course.maxGroupSize,
    'status': _courseStatusToBackend(course.status),
    'allowCustomTopic': course.allowCustomTopic,
    'milestones': course.milestones.map((e) => e.toJson()).toList(),
    'enrolledMssv': course.enrolledMssv,
  };

  TopicModel _topicFromJson(Map<String, dynamic> data) {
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
      status: _topicStatusFromBackend(data['status'] ?? 'approved'),
      proposingGroupId: data['proposingGroupId'] ?? '',
      proposingGroupName: data['proposingGroupName'] ?? '',
    );
  }

  String _courseStatusToBackend(String value) {
    return switch (value) {
      'open' => 'active',
      'closed' || 'completed' => 'archived',
      _ => value,
    };
  }

  String _courseStatusFromBackend(String value) {
    return switch (value) {
      'active' => 'open',
      'archived' => 'closed',
      _ => value,
    };
  }

  String _topicStatusFromBackend(String value) {
    return switch (value) {
      'approved' => 'available',
      _ => value,
    };
  }

  String _parseDate(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is DateTime) return value.toIso8601String();
    return '';
  }
}
