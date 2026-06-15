// Smoke tests cho các model mới — không cần Firebase, chạy nhanh
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:doan_phase1_giaodien/core/config/app_config.dart';
import 'package:doan_phase1_giaodien/models/course_milestone_model.dart';
import 'package:doan_phase1_giaodien/models/course_model.dart';
import 'package:doan_phase1_giaodien/models/document_model.dart';
import 'package:doan_phase1_giaodien/models/registration_model.dart';
import 'package:doan_phase1_giaodien/models/topic_attachment_model.dart';
import 'package:doan_phase1_giaodien/models/topic_model.dart';
import 'package:doan_phase1_giaodien/models/user_model.dart';
import 'package:doan_phase1_giaodien/services/task_service.dart';
import 'package:doan_phase1_giaodien/widgets/common/confirm_dialog_actions.dart';
import 'package:doan_phase1_giaodien/widgets/common/friend_tile_widget.dart';

void main() {
  group('StudentDashboard navigation', () {
    test('group card truyền group object sang trang chi tiết', () {
      final source = File(
        'lib/screens/home/student_dashboard_screen.dart',
      ).readAsStringSync();
      final groupCardStart = source.indexOf('Widget _buildGroupCard');
      expect(groupCardStart, isNonNegative);

      final groupCardSource = source.substring(
        groupCardStart,
        math.min(source.length, groupCardStart + 2600),
      );

      expect(groupCardSource, contains('AppConstants.routeGroupDetail'));
      expect(groupCardSource, contains('arguments: group'));
    });
  });

  group('Settings password change', () {
    test('settings mở màn đổi mật khẩu với chế độ nhập mật khẩu hiện tại', () {
      final source = File(
        'lib/screens/profile/settings_screen.dart',
      ).readAsStringSync();

      expect(source, contains("title: const Text('Đổi mật khẩu')"));
      expect(source, contains('AppConstants.routeChangePassword'));
      expect(source, contains('arguments: true'));
    });

    test('màn đổi mật khẩu từ settings re-auth trước khi update password', () {
      final source = File(
        'lib/screens/auth/change_password_screen.dart',
      ).readAsStringSync();

      expect(source, contains('requireCurrentPassword'));
      expect(source, contains('reauthenticateWithPassword'));
      expect(
        source.indexOf('reauthenticateWithPassword'),
        lessThan(source.indexOf('updatePassword')),
      );
    });

    test('Google-only account tạo password bằng account linking', () {
      final screenSource = File(
        'lib/screens/auth/change_password_screen.dart',
      ).readAsStringSync();
      final authSource = File(
        'lib/services/auth_service.dart',
      ).readAsStringSync();

      expect(screenSource, contains('_isCreatingPassword'));
      expect(screenSource, contains('reauthenticateWithGoogle'));
      expect(screenSource, contains('linkPasswordProvider'));
      expect(authSource, contains('linkWithCredential'));
      expect(authSource, contains('EmailAuthProvider.credential'));
    });
  });

  group('Avatar refresh', () {
    test('avatar upload trả URL mới để tránh cache ảnh cũ', () {
      final source = File(
        'lib/services/storage_service.dart',
      ).readAsStringSync();

      expect(source, contains("downloadUrl.contains('?') ? '&' : '?'"));
      expect(source, contains('DateTime.now().millisecondsSinceEpoch'));
    });

    test('UserAvatarWidget có fallback khi ảnh mạng lỗi', () {
      final source = File(
        'lib/widgets/common/user_avatar_widget.dart',
      ).readAsStringSync();

      expect(source, contains('CachedNetworkImage'));
      expect(source, contains('placeholder:'));
      expect(source, contains('errorWidget:'));
      expect(source, contains('_fallbackAvatar'));
    });

    test('group member response map avatarUrl sang Flutter model', () {
      final backendDto = File(
        'backend/src/main/java/com/doan/backend/modules/group/dto/response/GroupMemberResponse.java',
      ).readAsStringSync();
      final backendService = File(
        'backend/src/main/java/com/doan/backend/modules/group/service/impl/GroupServiceImpl.java',
      ).readAsStringSync();
      final flutterService = File(
        'lib/services/group_service.dart',
      ).readAsStringSync();

      expect(backendDto, contains('private String avatarUrl;'));
      expect(
        backendService,
        contains('.avatarUrl(user != null ? user.getAvatarUrl() : null)'),
      );
      expect(flutterService, contains("avatarUrl: member['avatarUrl'] ?? ''"));
    });

    test('getUsersByIds dùng REST summaries để lấy avatarUrl mới', () {
      final source = File('lib/services/user_service.dart').readAsStringSync();
      final methodStart = source.indexOf(
        'Future<List<UserModel>> getUsersByIds',
      );
      expect(methodStart, isNonNegative);
      final methodSource = source.substring(
        methodStart,
        math.min(source.length, methodStart + 900),
      );

      expect(methodSource, contains('ApiEndpoints.userSummaries()'));
      expect(methodSource, contains('ids.join'));
      expect(methodSource, contains('.map(_fromJson)'));
    });

    test('dashboard greeting cards render avatarUrl', () {
      final studentSource = File(
        'lib/screens/home/student_dashboard_screen.dart',
      ).readAsStringSync();
      final lecturerSource = File(
        'lib/screens/home/lecturer_dashboard_screen.dart',
      ).readAsStringSync();

      expect(studentSource, contains('UserAvatarWidget'));
      expect(studentSource, contains('avatarUrl: user?.avatarUrl'));
      expect(lecturerSource, contains('UserAvatarWidget'));
      expect(lecturerSource, contains('avatarUrl: user?.avatarUrl'));
    });

    test('edit profile giữ ảnh local preview sau khi upload thành công', () {
      final source = File(
        'lib/screens/profile/edit_profile_screen.dart',
      ).readAsStringSync();
      final successStart = source.indexOf('Đổi avatar thành công');
      final catchStart = source.indexOf('} catch (e)', successStart);

      expect(source, contains('_avatarPreviewFile'));
      expect(source, contains('_uploadingAvatar'));
      expect(successStart, isNonNegative);
      expect(catchStart, isNonNegative);
      expect(
        source.substring(successStart, catchStart),
        isNot(contains('_avatarPreviewFile = null')),
      );
    });

    test('edit profile giới hạn khoa sinh viên theo danh mục đăng ký', () {
      final source = File(
        'lib/screens/profile/edit_profile_screen.dart',
      ).readAsStringSync();

      expect(source, contains('DropdownButtonFormField<String>'));
      expect(source, contains('AppConstants.facultyOptions'));
      expect(source, contains('user.faculty = _selectedFaculty!'));
      expect(source, contains('if (!isLecturer)'));
      expect(source, isNot(contains('_facultyController')));
    });
  });

  group('Friend management integration', () {
    test('friendship APIs are exposed through usable profile actions', () {
      final screenSource = File(
        'lib/screens/profile/friend_list_screen.dart',
      ).readAsStringSync();
      final providerSource = File(
        'lib/providers/friendship_provider.dart',
      ).readAsStringSync();
      final serviceSource = File(
        'lib/services/friendship_service.dart',
      ).readAsStringSync();
      final endpointSource = File(
        'lib/core/api/api_endpoints.dart',
      ).readAsStringSync();

      expect(screenSource, contains('TabController('));
      expect(screenSource, contains('length: 3'));
      expect(screenSource, contains("tooltip: 'Tìm bạn'"));
      expect(screenSource, contains('const _SentRequestsTab()'));
      expect(screenSource, contains('const _FriendSearchScreen()'));
      expect(screenSource, contains('provider.sentRequests'));
      expect(screenSource, contains('provider.getFriendUser'));
      expect(screenSource, contains('SearchResultTileWidget'));
      expect(screenSource, isNot(contains('provider.getUserById(')));
      expect(providerSource, contains('friendshipStatusFor'));
      expect(providerSource, contains('_searchGeneration'));
      expect(providerSource, contains('loadMoreSearchResults'));
      expect(providerSource, contains('await reload(rethrowOnError: true)'));
      expect(providerSource, contains('isSendingTo'));
      expect(providerSource, contains('isActingOn'));
      expect(serviceSource, contains("data: {'receiverId': receiverId}"));
      expect(serviceSource, isNot(contains("'senderId': senderId")));
      expect(endpointSource, contains('friendshipSent()'));
      expect(endpointSource, contains('usersFriendSearch()'));
    });

    testWidgets('request actions fit on narrow screens with large text', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = UserModel.student(
        id: 'student-1',
        email: 'student@example.com',
        displayName: 'Sinh viên có tên rất dài để kiểm tra bố cục',
        faculty: 'Công nghệ thông tin',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: Scaffold(
              body: FriendTileWidget(
                user: user,
                actionLabel: 'Hủy kết bạn',
                actionColor: Colors.red,
                onAction: () {},
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Hủy kết bạn'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: Scaffold(
              body: PendingRequestTileWidget(
                user: user,
                onAccept: () {},
                onDecline: () {},
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Từ chối'), findsOneWidget);
      expect(find.byTooltip('Chấp nhận'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: Scaffold(
              body: PendingRequestTileWidget(
                user: user,
                isIncoming: false,
                onDecline: () {},
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Hủy lời mời'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: Scaffold(
              body: SearchResultTileWidget(
                user: user,
                friendshipStatus: 'pending_sent',
                onCancelRequest: () {},
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Hủy lời mời'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: Scaffold(
              body: SearchResultTileWidget(
                user: user,
                friendshipStatus: 'none',
                onSendRequest: () {},
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Gửi lời mời kết bạn'), findsOneWidget);
    });

    testWidgets('unfriend dialog actions keep destructive label on one line', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.2)),
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 260,
                  child: ConfirmDialogActions(
                    confirmText: 'Hủy kết bạn',
                    destructive: true,
                    onCancel: () {},
                    onConfirm: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final text = tester.widget<Text>(find.text('Hủy kết bạn'));
      expect(text.maxLines, 1);
    });

    test(
      'friend request notifications create backend event and open received tab',
      () {
        final friendshipServiceSource = File(
          'backend/src/main/java/com/doan/backend/modules/friendship/service/impl/FriendshipServiceImpl.java',
        ).readAsStringSync();
        final notificationTypesSource = File(
          'backend/src/main/java/com/doan/backend/modules/notification/entity/NotificationType.java',
        ).readAsStringSync();
        final notificationListenerSource = File(
          'backend/src/main/java/com/doan/backend/modules/notification/listener/NotificationEventListener.java',
        ).readAsStringSync();
        final notificationScreenSource = File(
          'lib/screens/notifications/notification_list_screen.dart',
        ).readAsStringSync();
        final friendListSource = File(
          'lib/screens/profile/friend_list_screen.dart',
        ).readAsStringSync();
        final routesSource = File(
          'lib/utils/app_routes.dart',
        ).readAsStringSync();
        final messagingSource = File(
          'lib/services/messaging_service.dart',
        ).readAsStringSync();
        final localNotificationSource = File(
          'lib/services/local_notification_service.dart',
        ).readAsStringSync();

        expect(
          friendshipServiceSource,
          contains('publishRequestReceived(saved)'),
        );
        expect(notificationTypesSource, contains('FRIEND_REQUEST_RECEIVED'));
        expect(notificationTypesSource, contains('REF_FRIENDSHIP'));
        expect(notificationListenerSource, contains('onFriendRequestReceived'));
        expect(
          notificationListenerSource,
          contains('sendPush(event.getReceiverId()'),
        );
        expect(
          notificationScreenSource,
          contains('AppConstants.routeFriendList'),
        );
        expect(notificationScreenSource, contains('arguments: 1'));
        expect(friendListSource, contains('initialTabIndex'));
        expect(
          friendListSource,
          contains('initialIndex: widget.initialTabIndex.clamp(0, 2)'),
        );
        expect(routesSource, contains('settings.arguments is int'));
        expect(
          messagingSource,
          contains('notificationTypeFriendRequestReceived'),
        );
        expect(
          localNotificationSource,
          contains('notificationPayloadFriendRequests'),
        );
      },
    );
  });

  group('Group chat tab', () {
    test(
      'group detail embeds chat instead of nesting a scaffold in tab body',
      () {
        final source = File(
          'lib/screens/groups/group_detail_screen.dart',
        ).readAsStringSync();

        expect(
          source,
          contains('GroupChatScreen(group: _group, embedded: true)'),
        );
      },
    );

    test('message provider marks first chat load as loading', () {
      final source = File(
        'lib/providers/message_provider.dart',
      ).readAsStringSync();
      final loadStart = source.indexOf('void loadMessages');
      final loadSource = source.substring(
        loadStart,
        math.min(source.length, loadStart + 700),
      );

      expect(loadSource, contains('_messages = []'));
      expect(loadSource, contains('_isLoading = true'));
      expect(loadSource, contains('_messagesSubscription?.cancel()'));
      expect(source, contains('void _notifyStateChanged()'));
      expect(source, contains('SchedulerBinding.instance.schedulerPhase'));
      expect(
        source,
        isNot(
          contains(
            'WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners())',
          ),
        ),
      );
    });

    test(
      'chat attachments are persisted as group documents and rendered in messages',
      () {
        final chatSource = File(
          'lib/screens/groups/group_chat_screen.dart',
        ).readAsStringSync();
        final documentProviderSource = File(
          'lib/providers/document_provider.dart',
        ).readAsStringSync();
        final messageProviderSource = File(
          'lib/providers/message_provider.dart',
        ).readAsStringSync();
        final messageServiceSource = File(
          'lib/services/message_service.dart',
        ).readAsStringSync();
        final messageModelSource = File(
          'lib/models/message_model.dart',
        ).readAsStringSync();
        final bubbleSource = File(
          'lib/widgets/common/chat_bubble_widget.dart',
        ).readAsStringSync();
        final documentTabSource = File(
          'lib/widgets/groups/group_documents_tab.dart',
        ).readAsStringSync();
        final documentScreenSource = File(
          'lib/screens/groups/group_documents_screen.dart',
        ).readAsStringSync();
        final storageSource = File(
          'lib/services/storage_service.dart',
        ).readAsStringSync();
        final backendDocumentService = File(
          'backend/src/main/java/com/doan/backend/modules/document/service/impl/GroupDocumentServiceImpl.java',
        ).readAsStringSync();

        expect(chatSource, contains('FilePicker.platform.pickFiles'));
        expect(chatSource, contains("'xlsx'"));
        expect(chatSource, contains("'txt'"));
        expect(documentScreenSource, contains("'xlsx'"));
        expect(documentScreenSource, contains("'txt'"));
        expect(storageSource, contains("'xlsx'"));
        expect(storageSource, contains("'txt'"));
        expect(storageSource, contains('spreadsheetml.sheet'));
        expect(storageSource, contains('text/plain'));
        expect(backendDocumentService, contains('"xlsx"'));
        expect(backendDocumentService, contains('"txt"'));
        expect(chatSource, contains('uploadFileAndCreateMetadata'));
        expect(chatSource, contains('sendAttachmentMessage'));
        expect(chatSource, contains('isSelf && message.isText'));
        expect(documentProviderSource, contains('Future<DocumentModel?>'));
        expect(documentProviderSource, contains('void _notifyStateChanged()'));
        expect(
          documentProviderSource,
          contains('SchedulerBinding.instance.schedulerPhase'),
        );
        expect(documentProviderSource, contains('_documentsRevision'));
        expect(documentProviderSource, contains('revisionAtStart'));
        expect(
          documentProviderSource,
          contains('revisionAtStart == _documentsRevision'),
        );
        expect(documentProviderSource, contains('_selectGroup(groupId)'));
        expect(
          documentProviderSource,
          isNot(
            contains(
              'WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners())',
            ),
          ),
        );
        expect(
          messageProviderSource,
          contains("type: isImage ? 'image' : 'file'"),
        );
        expect(messageServiceSource, contains("'documentId': documentId"));
        expect(
          messageServiceSource,
          isNot(contains("doc.data()['createdAt'] != null")),
        );
        expect(
          messageModelSource,
          contains("final createdAtVal = data['createdAt']"),
        );
        expect(bubbleSource, contains('Image.network'));
        expect(bubbleSource, contains('launchUrl'));
        expect(
          documentTabSource,
          contains('Ảnh và file gửi trong trò chuyện sẽ xuất hiện tại đây.'),
        );
      },
    );

    test('Firebase Storage authorizes supported authenticated uploads', () {
      final firebaseConfig = File('firebase.json').readAsStringSync();
      final rules = File('storage.rules').readAsStringSync();
      final documentStorage = File(
        'lib/services/storage_service.dart',
      ).readAsStringSync();
      final topicStorage = File(
        'lib/services/topic_attachment_storage_service.dart',
      ).readAsStringSync();

      expect(firebaseConfig, contains('"rules": "storage.rules"'));
      expect(rules, contains('match /groups/{groupId}/documents/{fileName}'));
      expect(
        rules,
        contains(
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        ),
      );
      expect(rules, contains('text/plain'));
      expect(rules, contains('allow create: if signedIn()'));
      expect(documentStorage, contains('onError: (_)'));
      expect(topicStorage, contains('onError: (_)'));
    });
  });

  group('Task REST dates', () {
    test('local due date is sent as backend Instant with timezone', () {
      const localIso = '2026-05-30T19:35:00.000';
      final expected = DateTime.parse(localIso).toUtc().toIso8601String();
      final normalized = normalizeTaskDueDateForRest(localIso);

      expect(normalized, expected);
      expect(normalized, endsWith('Z'));
      expect(normalized, isNot(localIso));
    });

    test('task create and update payloads normalize dueDate for REST', () {
      final source = File('lib/services/task_service.dart').readAsStringSync();

      expect(source, contains("data['dueDate'] = normalizeTaskDueDateForRest"));
      expect(source, contains('copy[\'dueDate\'] = _toIsoDate'));
      expect(source, contains('value.toUtc().toIso8601String()'));
      expect(source, isNot(contains("data['dueDate'] = DateTime.tryParse")));
    });
  });

  group('Task detail assignees', () {
    test('task detail deduplicates assignee and creator ids', () {
      final source = File(
        'lib/screens/groups/task_detail_screen.dart',
      ).readAsStringSync();

      expect(
        source,
        contains('final ids = <String>{...widget.task.assigneeIds}'),
      );
      expect(source, contains('ids.toList()'));
      expect(
        source,
        contains('final usersById = {for (final user in users) user.id: user}'),
      );
      expect(source, contains('widget.task.assigneeIds'));
      expect(source, contains('.toSet()'));
      expect(
        source,
        isNot(contains('final ids = [...widget.task.assigneeIds]')),
      );
    });

    test('task detail exposes delete action only for group leader', () {
      final source = File(
        'lib/screens/groups/task_detail_screen.dart',
      ).readAsStringSync();
      final backendService = File(
        'backend/src/main/java/com/doan/backend/modules/task/service/impl/TaskServiceImpl.java',
      ).readAsStringSync();

      expect(
        source,
        contains("final isLeader = widget.group?.leaderId == currentUserId"),
      );
      expect(source, contains('if (isLeader)'));
      expect(source, contains("tooltip: 'Xóa công việc'"));
      expect(source, contains('deleteTask('));
      expect(source, contains('ConfirmDialogActions'));
      expect(source, contains("confirmText: 'Xóa'"));
      expect(source, contains('destructive: true'));
      expect(backendService, contains('requireLeader(group, principal);'));
      expect(backendService, contains('taskRepository.delete(task);'));
    });
  });

  group('Group members layout', () {
    test('member name truncates before current-user label', () {
      final source = File(
        'lib/widgets/common/member_tile_widget.dart',
      ).readAsStringSync();
      final titleStart = source.indexOf('title: Row');
      expect(titleStart, isNonNegative);
      final titleSource = source.substring(
        titleStart,
        math.min(source.length, titleStart + 700),
      );

      expect(titleSource, contains('Expanded'));
      expect(titleSource, contains('maxLines: 1'));
      expect(titleSource, contains('overflow: TextOverflow.ellipsis'));
      expect(titleSource, contains("'(bạn)'"));
    });
  });

  group('Topic proposal validation', () {
    test('group size error hides range dash when min and max are equal', () {
      final source = File(
        'lib/screens/courses/topic_form_screen.dart',
      ).readAsStringSync();

      expect(source, contains('String _requiredGroupSizeLabel'));
      expect(source, contains('course.minGroupSize == course.maxGroupSize'));
      expect(
        source,
        contains(
          r"'Nhóm cần có $requiredSize thành viên (hiện tại: $memberCount)'",
        ),
      );
      expect(
        source,
        isNot(
          contains(
            "'Nhóm cần có \${_course!.minGroupSize}-\${_course!.maxGroupSize}",
          ),
        ),
      );
    });
  });

  group('Topic proposal approval workflow', () {
    test('topic proposing group backfill uses a new migration after V15', () {
      final v15 = File(
        'backend/src/main/resources/db/migration/V15__add_topic_proposing_group_id.sql',
      ).readAsStringSync();
      final v16 = File(
        'backend/src/main/resources/db/migration/V16__backfill_topic_proposing_group_id.sql',
      ).readAsStringSync();

      expect(v15, contains('ADD COLUMN IF NOT EXISTS proposing_group_id'));
      expect(v15, isNot(contains('UPDATE topics')));
      expect(v16, contains('UPDATE topics t'));
      expect(v16, contains('SET proposing_group_id = g.id'));
    });

    test('student proposal sends proposing group id to backend', () {
      final modelSource = File(
        'lib/models/topic_model.dart',
      ).readAsStringSync();
      final serviceSource = File(
        'lib/services/topic_service.dart',
      ).readAsStringSync();

      expect(modelSource, contains('String get proposingGroupName'));
      expect(
        serviceSource,
        contains("'proposingGroupId': topic.proposingGroupId.isEmpty"),
      );
      expect(serviceSource, contains("data['proposingGroupName']"));
    });

    test('lecturer dashboard opens topic proposal approval screen', () {
      final dashboardSource = File(
        'lib/screens/home/lecturer_dashboard_screen.dart',
      ).readAsStringSync();
      final routesSource = File('lib/utils/app_routes.dart').readAsStringSync();

      expect(
        dashboardSource,
        contains('AppConstants.routeTopicProposalApproval'),
      );
      expect(
        dashboardSource,
        isNot(contains('AppConstants.routeRegistrationList')),
      );
      expect(routesSource, contains('TopicProposalApprovalScreen'));
      expect(routesSource, contains('routeTopicProposalApproval'));
    });

    test('backend assigns approved proposed topic to proposing group', () {
      final topicServiceSource = File(
        'backend/src/main/java/com/doan/backend/modules/topic/service/impl/TopicServiceImpl.java',
      ).readAsStringSync();
      final registrationServiceSource = File(
        'backend/src/main/java/com/doan/backend/modules/registration/service/impl/RegistrationServiceImpl.java',
      ).readAsStringSync();
      final listenerSource = File(
        'backend/src/main/java/com/doan/backend/modules/notification/listener/NotificationEventListener.java',
      ).readAsStringSync();

      expect(topicServiceSource, contains('setProposingGroupId'));
      expect(topicServiceSource, contains('approveProposedTopic'));
      expect(
        registrationServiceSource,
        contains('RegistrationStatus.APPROVED'),
      );
      expect(registrationServiceSource, contains('GroupStatus.REGISTERED'));
      expect(
        registrationServiceSource,
        contains('createApprovedRegistration(topic, group, reviewedBy, false)'),
      );
      expect(listenerSource, contains('displayName(event.getProposedBy())'));
      expect(listenerSource, contains('topicApprovalRecipients'));
    });

    test(
      'topic deletion uses backend cancellation event instead of client notification throw',
      () {
        final courseServiceSource = File(
          'lib/services/course_service.dart',
        ).readAsStringSync();
        final topicListSource = File(
          'lib/screens/courses/topic_list_screen.dart',
        ).readAsStringSync();
        final backendTopicServiceSource = File(
          'backend/src/main/java/com/doan/backend/modules/topic/service/impl/TopicServiceImpl.java',
        ).readAsStringSync();
        final listenerSource = File(
          'backend/src/main/java/com/doan/backend/modules/notification/listener/NotificationEventListener.java',
        ).readAsStringSync();

        expect(courseServiceSource, isNot(contains('UnsupportedError')));
        expect(topicListSource, contains('Lý do hủy đề tài'));
        expect(topicListSource, contains('cancellationReason'));
        expect(backendTopicServiceSource, contains('publishDeleted'));
        expect(backendTopicServiceSource, contains('GroupStatus.FORMING'));
        expect(listenerSource, contains('onTopicDeleted'));
      },
    );

    test('reject dialogs do not dispose active text controllers after pop', () {
      final files = [
        'lib/screens/courses/topic_proposal_approval_screen.dart',
        'lib/screens/courses/registration_approval_screen.dart',
        'lib/screens/courses/registration_detail_screen.dart',
      ];

      for (final file in files) {
        final source = File(file).readAsStringSync();
        expect(source, isNot(contains('reasonCtrl')));
        expect(source, isNot(contains('.then((_) =>')));
        expect(source, contains('onChanged: (value) => reason = value'));
        expect(source, contains('FocusScope.of(ctx).unfocus()'));
      }
    });
  });

  group('Topic registration eligibility', () {
    test(
      'topic detail disables registration after group already has a topic',
      () {
        final source = File(
          'lib/screens/courses/topic_detail_screen.dart',
        ).readAsStringSync();
        final errorSource = File(
          'lib/core/api/api_exception.dart',
        ).readAsStringSync();

        expect(source, contains('_loadRegistrationEligibility'));
        expect(source, contains('groupHasRegistrationInCourse'));
        expect(source, contains('_groupHasRegistrationInCourse'));
        expect(source, contains('Nhóm đã có đề tài trong môn học này'));
        expect(
          source,
          contains('setState(() => _groupHasRegistrationInCourse = true)'),
        );
        expect(source, contains('_registrationErrorMessage'));
        expect(errorSource, contains("'REGISTRATION_ALREADY_EXISTS'"));
        expect(errorSource, contains('Nhóm đã có đề tài trong môn học này'));
      },
    );
  });

  group('Registration dates', () {
    test('registration model formats ISO dates as dd-MM-yyyy HH:mm', () {
      final registration = RegistrationModel.full(
        id: 'reg1',
        groupId: 'group1',
        topicId: 'topic1',
        courseId: 'course1',
        submittedAt: '2026-05-23T12:18:21.696530',
        reviewedAt: '2026-05-23T13:05:00',
      );

      expect(registration.submittedAtDisplay, '23-05-2026 12:18');
      expect(registration.reviewedAtDisplay, '23-05-2026 13:05');
    });

    test('registration UI uses display date getters', () {
      final files = [
        'lib/widgets/groups/group_registration_tab.dart',
        'lib/screens/courses/registration_detail_screen.dart',
        'lib/screens/courses/registration_approval_screen.dart',
        'lib/screens/courses/topic_detail_screen.dart',
      ];

      for (final file in files) {
        final source = File(file).readAsStringSync();
        expect(source, contains('submittedAtDisplay'));
        expect(source, isNot(contains(r'${reg.submittedAt}')));
        expect(source, isNot(contains(r'${r.submittedAt}')));
      }
    });
  });

  group('AppConfig', () {
    test('apiBaseUrls có USB reverse và LAN fallback', () {
      expect(AppConfig.apiBaseUrls, contains('http://127.0.0.1:8080'));
      expect(AppConfig.apiBaseUrls, contains('http://172.16.96.143:8080'));
    });
  });

  group('CourseModel', () {
    test('fromFirestore tạo đúng object', () {
      final data = {
        'name': 'Lập trình di động',
        'code': 'MO001',
        'semester': 'HK1',
        'academicYear': '2025-2026',
        'lecturerIds': ['uid1'],
        'minGroupSize': 3,
        'maxGroupSize': 5,
        'description': 'Mô tả môn học',
        'status': 'open',
        'allowCustomTopic': false,
      };
      final course = CourseModel.fromFirestore(data, 'course1');
      expect(course.id, 'course1');
      expect(course.name, 'Lập trình di động');
      expect(course.code, 'MO001');
      expect(course.status, 'open');
      expect(course.isOpen, isTrue);
      expect(course.lecturerIds, ['uid1']);
    });

    test('toFirestore trả về đúng map', () {
      final course = CourseModel.full(
        id: 'c1',
        name: 'Test',
        code: 'T001',
        status: 'open',
        milestones: const [
          CourseMilestoneModel(weekNumber: 2, title: 'Chốt nhóm'),
        ],
      );
      final map = course.toFirestore();
      expect(map['name'], 'Test');
      expect(map['code'], 'T001');
      expect(map['status'], 'open');
      expect(map['milestones'], [
        {'weekNumber': 2, 'title': 'Chốt nhóm'},
      ]);
      expect(map.containsKey('id'), isFalse); // id không được ghi vào Firestore
    });

    test('fromFirestore map mốc thời gian theo tuần', () {
      final course = CourseModel.fromFirestore({
        'milestones': [
          {'weekNumber': 3, 'title': 'Báo cáo tiến độ'},
        ],
      }, 'course1');
      expect(course.milestones.single.weekNumber, 3);
      expect(course.milestones.single.title, 'Báo cáo tiến độ');
    });

    test('fromFirestore xử lý dữ liệu thiếu với giá trị mặc định', () {
      final course = CourseModel.fromFirestore({}, 'empty');
      expect(course.id, 'empty');
      expect(course.name, '');
      expect(course.status, 'open');
      expect(course.minGroupSize, 3);
      expect(course.maxGroupSize, 5);
    });

    test('closed status không còn là môn đang mở', () {
      final course = CourseModel.full(
        id: 'c1',
        name: 'Test',
        code: 'T001',
        status: 'open',
      );

      course.status = 'closed';

      expect(course.status, 'closed');
      expect(course.isOpen, isFalse);
    });

    test('group size label hides range when min and max are equal', () {
      final fixedSizeCourse = CourseModel.full(
        id: 'c1',
        name: 'Test',
        code: 'T001',
        minGroupSize: 3,
        maxGroupSize: 3,
      );
      final rangeSizeCourse = CourseModel.full(
        id: 'c2',
        name: 'Test 2',
        code: 'T002',
        minGroupSize: 3,
        maxGroupSize: 5,
      );
      final cardSource = File(
        'lib/widgets/common/course_card_widget.dart',
      ).readAsStringSync();

      expect(fixedSizeCourse.groupSizeLabel, '3 SV/nhóm');
      expect(rangeSizeCourse.groupSizeLabel, '3-5 SV/nhóm');
      expect(cardSource, contains('course.groupSizeLabel'));
      expect(cardSource, isNot(contains('minGroupSize}')));
    });
  });

  group('TopicModel', () {
    test('fromFirestore tạo đúng object', () {
      final data = {
        'courseId': 'c1',
        'title': 'App đặt xe',
        'description': 'Ứng dụng đặt xe online',
        'technologies': ['Flutter', 'Firebase'],
        'difficulty': 'hard',
        'maxGroups': 3,
        'currentGroups': 1,
        'lecturerId': 'lec1',
        'isCustom': false,
        'status': 'available',
      };
      final topic = TopicModel.fromFirestore(data, 'topic1');
      expect(topic.id, 'topic1');
      expect(topic.title, 'App đặt xe');
      expect(topic.difficulty, 'hard');
      expect(topic.technologies, ['Flutter', 'Firebase']);
      expect(topic.isFull, isFalse);
      expect(topic.remainingSlots, 2);
    });

    test('toFirestore trả về đúng map', () {
      final topic = TopicModel.full(
        id: 't1',
        courseId: 'c1',
        title: 'Test topic',
        status: 'available',
      );
      final map = topic.toFirestore();
      expect(map['courseId'], 'c1');
      expect(map['title'], 'Test topic');
      expect(map['status'], 'available');
    });

    test('isFull và isAvailable hoạt động đúng', () {
      final full = TopicModel.full(
        id: 't1',
        courseId: 'c1',
        title: 'Full topic',
        maxGroups: 2,
        currentGroups: 2,
        status: 'available',
      );
      expect(full.isFull, isTrue);
      expect(full.isAvailable, isFalse);
      expect(full.remainingSlots, 0);
    });
  });

  test('DocumentModel fromRestJson maps backend metadata fields', () {
    final doc = DocumentModel.fromRestJson({
      'id': 'doc-1',
      'groupId': 'group-1',
      'name': 'spec.pdf',
      'downloadUrl': 'https://storage.example/spec.pdf',
      'storagePath': 'groups/group-1/documents/spec.pdf',
      'fileType': 'pdf',
      'sizeBytes': 2048,
      'uploadedBy': 'user-1',
      'uploadedByName': 'User One',
      'createdAt': '2026-05-23T00:00:00Z',
    });

    expect(doc.id, 'doc-1');
    expect(doc.url, 'https://storage.example/spec.pdf');
    expect(doc.storagePath, 'groups/group-1/documents/spec.pdf');
    expect(doc.size, 2048);
  });

  test('TopicAttachmentModel fromRestJson maps backend attachment fields', () {
    final attachment = TopicAttachmentModel.fromRestJson({
      'id': 'att-1',
      'topicId': 'topic-1',
      'fileName': 'brief.pdf',
      'downloadUrl': 'https://storage.example/brief.pdf',
      'storagePath': 'topics/topic-1/attachments/brief.pdf',
      'fileType': 'pdf',
      'sizeBytes': 1024,
      'uploadedBy': 'lecturer-1',
      'uploadedAt': '2026-05-23T00:00:00Z',
    });

    expect(attachment.id, 'att-1');
    expect(attachment.fileName, 'brief.pdf');
    expect(attachment.extension, 'pdf');
    expect(attachment.sizeBytes, 1024);
  });
}
