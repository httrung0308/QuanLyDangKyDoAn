class ApiEndpoints {
  static const String users = '/api/v1/users';
  static const String courses = '/api/v1/courses';
  static const String topics = '/api/v1/topics';
  static const String groups = '/api/v1/groups';
  static const String registrations = '/api/v1/registrations';
  static const String joinRequests = '/api/v1/join-requests';
  static const String tasks = '/api/v1/tasks';
  static const String peerReviews = '/api/v1/peer-reviews';
  static const String friendships = '/api/v1/friendships';
  static const String notifications = '/api/v1/notifications';
  static const String admin = '/api/v1/admin';

  // User sub-endpoints
  static const String userMe = '$users/me';
  static String userById(String id) => '$users/$id';
  static String userSummaries() => '$users/summaries';
  static String userRegister() => '$users/register';
  static String userFcmToken() => '$users/me/fcm-token';
  static String userPasswordChanged() => '$users/me/password-changed';
  static String usersSearch() => '$admin/users';
  static String usersFriendSearch() => '$users/search';

  // Course sub-endpoints
  static String courseById(String id) => '$courses/$id';
  static String courseTopics(String courseId) => '$courses/$courseId/topics';
  static String courseGroups(String courseId) => '$courses/$courseId/groups';
  static String courseOpenGroups(String courseId) =>
      '$courses/$courseId/groups/open';
  static String courseEnrollStudents(String id) =>
      '$courses/$id/enroll-students';
  static String courseStudents(String id) => '$courses/$id/students';

  // Topic sub-endpoints
  static String topicById(String id) => '$topics/$id';
  static String topicApprove(String id) => '$topics/$id/approve';
  static String topicReject(String id) => '$topics/$id/reject';
  static String topicCreate(String courseId) => '$courses/$courseId/topics';
  static String topicAttachmentMetadata(String topicId) =>
      '$topics/$topicId/attachments/metadata';
  static String topicAttachmentById(String id) =>
      '/api/v1/topic-attachments/$id';

  // Group sub-endpoints
  static String userMeGroups() => '$users/me/groups';
  static String groupById(String id) => '$groups/$id';
  static String groupJoin() => '$groups/join';
  static String groupInvitePreview(String code) =>
      '$groups/invite/$code/preview';
  static String groupMembers(String groupId) => '$groups/$groupId/members';
  static String groupLeave(String groupId) => '$groups/$groupId/leave';
  static String groupTransferLeader(String groupId) =>
      '$groups/$groupId/transfer-leader';
  static String groupDocuments(String groupId) => '$groups/$groupId/documents';
  static String groupDocumentMetadata(String groupId) =>
      '$groups/$groupId/documents/metadata';
  static String groupDocumentById(String id) => '/api/v1/group-documents/$id';

  // Registration sub-endpoints
  static String registrationById(String id) => '$registrations/$id';
  static String registrationApprove(String id) => '$registrations/$id/approve';
  static String registrationReject(String id) => '$registrations/$id/reject';
  static String registrationCancel(String id) => '$registrations/$id/cancel';
  static String registrationsByGroup(String groupId) =>
      '$groups/$groupId/registrations';
  static String registrationsByTopic(String topicId) =>
      '$registrations/topic/$topicId';

  // Join Request sub-endpoints
  static String joinRequestById(String id) => '$joinRequests/$id';
  static String joinRequestsByGroup(String groupId) =>
      '$groups/$groupId/join-requests';
  static String joinRequestApprove(String id) => '$joinRequests/$id/approve';
  static String joinRequestReject(String id) => '$joinRequests/$id/reject';

  // Task sub-endpoints
  static String taskById(String id) => '$tasks/$id';
  static String tasksByGroup(String groupId) => '$groups/$groupId/tasks';

  // Peer review sub-endpoints
  static String peerReviewById(String id) => '$peerReviews/$id';
  static String peerReviewsBatch() => '$peerReviews/batch';
  static String peerReviewsByGroup(String groupId) =>
      '$groups/$groupId/peer-reviews';
  static String peerReviewsSubmitted(String groupId) =>
      '$groups/$groupId/peer-reviews/submitted';
  static String peerReviewsSubmittedMine(String groupId) =>
      '$groups/$groupId/peer-reviews/submitted/me';
  static String peerReviewsReceived() => '$users/me/peer-reviews/received';

  // Friendship sub-endpoints
  static String friendshipById(String id) => '$friendships/$id';
  static String friendshipPending() => '$friendships/pending';
  static String friendshipSent() => '$friendships/sent';
  static String friendshipAccept(String id) => '$friendships/$id/accept';
  static String friendshipReject(String id) => '$friendships/$id/reject';

  // Notification sub-endpoints
  static String notificationsMine() => '$notifications/me';
  static String notificationsUnreadCount() => '$notifications/me/unread-count';
  static String notificationById(String id) => '$notifications/$id';
  static String notificationMarkRead(String id) => '$notifications/$id/read';
  static String notificationsMarkAllRead() => '$notifications/read-all';

  // Admin sub-endpoints
  static const String adminCreateLecturer = '$admin/lecturers';
  static String adminUploadStudents(String courseId) =>
      '$admin/courses/$courseId/upload-student-list';
  static String adminDashboardStats() => '$admin/dashboard/stats';
  static String adminDisableUser(String id) => '$admin/users/$id/disable';
  static String adminEnableUser(String id) => '$admin/users/$id/enable';
}
