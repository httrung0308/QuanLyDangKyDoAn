package com.doan.backend.modules.notification.listener;

import com.doan.backend.firebase.FcmService;
import com.doan.backend.modules.friendship.event.FriendRequestReceivedEvent;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.joinrequest.event.JoinRequestApprovedEvent;
import com.doan.backend.modules.joinrequest.event.JoinRequestRejectedEvent;
import com.doan.backend.modules.notification.entity.NotificationType;
import com.doan.backend.modules.notification.service.NotificationService;
import com.doan.backend.modules.registration.event.RegistrationApprovedEvent;
import com.doan.backend.modules.registration.event.RegistrationRejectedEvent;
import com.doan.backend.modules.task.event.TaskAssignedEvent;
import com.doan.backend.modules.topic.event.TopicApprovedEvent;
import com.doan.backend.modules.topic.event.TopicDeletedEvent;
import com.doan.backend.modules.topic.event.TopicProposedEvent;
import com.doan.backend.modules.topic.event.TopicRejectedEvent;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import com.doan.backend.modules.user.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

import java.util.HashSet;
import java.util.Map;
import java.util.Set;

@Slf4j
@Component
@RequiredArgsConstructor
public class NotificationEventListener {

    private final NotificationService notificationService;
    private final FcmService fcmService;
    private final UserService userService;
    private final GroupMemberRepository groupMemberRepository;

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onRegistrationApproved(RegistrationApprovedEvent event) {
        String title = "Đăng ký đề tài được duyệt";
        String body = String.format("Nhóm của bạn đã được duyệt đăng ký đề tài (ID: %s)", event.getRegistrationId());
        Map<String, String> data = Map.of(
                "type", NotificationType.REGISTRATION_APPROVED,
                "referenceId", event.getRegistrationId().toString(),
                "referenceType", NotificationType.REF_REGISTRATION);

        notificationService.create(event.getLeaderId(), NotificationType.REGISTRATION_APPROVED,
                title, body, event.getRegistrationId(), NotificationType.REF_REGISTRATION);
        sendPush(event.getLeaderId(), title, body, data);
    }

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onRegistrationRejected(RegistrationRejectedEvent event) {
        String title = "Đăng ký đề tài bị từ chối";
        String body = event.getReason() != null && !event.getReason().isBlank()
                ? event.getReason()
                : "Đăng ký đề tài của nhóm bạn đã bị từ chối";
        Map<String, String> data = Map.of(
                "type", NotificationType.REGISTRATION_REJECTED,
                "referenceId", event.getRegistrationId().toString(),
                "referenceType", NotificationType.REF_REGISTRATION);

        notificationService.create(event.getLeaderId(), NotificationType.REGISTRATION_REJECTED,
                title, body, event.getRegistrationId(), NotificationType.REF_REGISTRATION);
        sendPush(event.getLeaderId(), title, body, data);
    }

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onJoinRequestApproved(JoinRequestApprovedEvent event) {
        String title = "Yêu cầu tham gia được chấp nhận";
        String body = String.format("Yêu cầu tham gia nhóm (ID: %s) đã được chấp nhận", event.getJoinRequestId());
        Map<String, String> data = Map.of(
                "type", NotificationType.JOIN_REQUEST_APPROVED,
                "referenceId", event.getJoinRequestId().toString(),
                "referenceType", NotificationType.REF_JOIN_REQUEST);

        notificationService.create(event.getRequesterId(), NotificationType.JOIN_REQUEST_APPROVED,
                title, body, event.getJoinRequestId(), NotificationType.REF_JOIN_REQUEST);
        sendPush(event.getRequesterId(), title, body, data);
    }

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onJoinRequestRejected(JoinRequestRejectedEvent event) {
        String title = "Yêu cầu tham gia bị từ chối";
        String body = "Yêu cầu tham gia nhóm đã bị từ chối";
        Map<String, String> data = Map.of(
                "type", NotificationType.JOIN_REQUEST_REJECTED,
                "referenceId", event.getJoinRequestId().toString(),
                "referenceType", NotificationType.REF_JOIN_REQUEST);

        notificationService.create(event.getRequesterId(), NotificationType.JOIN_REQUEST_REJECTED,
                title, body, event.getJoinRequestId(), NotificationType.REF_JOIN_REQUEST);
        sendPush(event.getRequesterId(), title, body, data);
    }

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onTaskAssigned(TaskAssignedEvent event) {
        String title = "Bạn được giao nhiệm vụ mới";
        String body = String.format("Nhiệm vụ: %s", event.getTitle());
        Map<String, String> data = Map.of(
                "type", NotificationType.TASK_ASSIGNED,
                "referenceId", event.getTaskId().toString(),
                "referenceType", NotificationType.REF_TASK);

        for (String assigneeId : event.getAssigneeIds()) {
            notificationService.create(assigneeId, NotificationType.TASK_ASSIGNED,
                    title, body, event.getTaskId(), NotificationType.REF_TASK);
            sendPush(assigneeId, title, body, data);
        }
    }

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onTopicProposed(TopicProposedEvent event) {
        String title = "Sinh viên đề xuất đề tài mới";
        String body = String.format("Đề tài: %s — Sinh viên: %s",
                event.getTitle(), displayName(event.getProposedBy()));
        Map<String, String> data = Map.of(
                "type", NotificationType.TOPIC_PROPOSED,
                "referenceId", event.getTopicId().toString(),
                "referenceType", NotificationType.REF_TOPIC);

        notificationService.create(event.getLecturerId(), NotificationType.TOPIC_PROPOSED,
                title, body, event.getTopicId(), NotificationType.REF_TOPIC);
        sendPush(event.getLecturerId(), title, body, data);
    }

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onTopicApproved(TopicApprovedEvent event) {
        String title = "Đề tài được duyệt";
        String body = String.format("Đề tài \"%s\" đã được duyệt", event.getTitle());
        Map<String, String> data = Map.of(
                "type", NotificationType.TOPIC_APPROVED,
                "referenceId", event.getTopicId().toString(),
                "referenceType", NotificationType.REF_TOPIC);

        for (String userId : topicApprovalRecipients(event)) {
            notificationService.create(userId, NotificationType.TOPIC_APPROVED,
                    title, body, event.getTopicId(), NotificationType.REF_TOPIC);
            sendPush(userId, title, body, data);
        }
    }

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onTopicRejected(TopicRejectedEvent event) {
        String title = "Đề tài bị từ chối";
        String body = event.getReason() != null && !event.getReason().isBlank()
                ? event.getReason()
                : String.format("Đề tài \"%s\" đã bị từ chối", event.getTitle());
        Map<String, String> data = Map.of(
                "type", NotificationType.TOPIC_REJECTED,
                "referenceId", event.getTopicId().toString(),
                "referenceType", NotificationType.REF_TOPIC);

        notificationService.create(event.getProposedBy(), NotificationType.TOPIC_REJECTED,
                title, body, event.getTopicId(), NotificationType.REF_TOPIC);
        sendPush(event.getProposedBy(), title, body, data);
    }

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onTopicDeleted(TopicDeletedEvent event) {
        String title = "Đề tài đã bị hủy";
        String body = event.getReason() != null && !event.getReason().isBlank()
                ? String.format("Đề tài \"%s\" đã bị hủy. Lý do: %s", event.getTitle(), event.getReason())
                : String.format("Đề tài \"%s\" đã bị giảng viên hủy bỏ.", event.getTitle());
        Map<String, String> data = Map.of(
                "type", NotificationType.TOPIC_DELETED,
                "referenceId", event.getTopicId().toString(),
                "referenceType", NotificationType.REF_TOPIC);

        for (String userId : event.getRecipientIds()) {
            notificationService.create(userId, NotificationType.TOPIC_DELETED,
                    title, body, event.getTopicId(), NotificationType.REF_TOPIC);
            sendPush(userId, title, body, data);
        }
    }

    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void onFriendRequestReceived(FriendRequestReceivedEvent event) {
        String senderName = displayName(event.getSenderId());
        String title = "Lời mời kết bạn mới";
        String body = String.format("%s đã gửi cho bạn lời mời kết bạn.", senderName);
        Map<String, String> data = Map.of(
                "type", NotificationType.FRIEND_REQUEST_RECEIVED,
                "referenceId", event.getFriendshipId().toString(),
                "referenceType", NotificationType.REF_FRIENDSHIP);

        notificationService.create(event.getReceiverId(), NotificationType.FRIEND_REQUEST_RECEIVED,
                title, body, event.getFriendshipId(), NotificationType.REF_FRIENDSHIP);
        sendPush(event.getReceiverId(), title, body, data);
    }

    private void sendPush(String uid, String title, String body, Map<String, String> data) {
        userService.getFcmToken(uid).ifPresent(token ->
                fcmService.sendToToken(token, title, body, data));
    }

    private String displayName(String uid) {
        UserSummaryResponse user = userService.findSummaryByUid(uid);
        if (user == null) return uid;
        if (user.getDisplayName() != null && !user.getDisplayName().isBlank()) {
            return user.getDisplayName();
        }
        if (user.getEmail() != null && !user.getEmail().isBlank()) {
            return user.getEmail();
        }
        return uid;
    }

    private Set<String> topicApprovalRecipients(TopicApprovedEvent event) {
        Set<String> recipients = new HashSet<>();
        if (event.getProposedBy() != null && !event.getProposedBy().isBlank()) {
            recipients.add(event.getProposedBy());
        }
        if (event.getProposingGroupId() != null) {
            groupMemberRepository.findByGroupId(event.getProposingGroupId())
                    .forEach(member -> recipients.add(member.getUserId()));
        }
        return recipients;
    }
}
