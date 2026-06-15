package com.doan.backend.common.exception;

import lombok.Getter;
import org.springframework.http.HttpStatus;

@Getter
public enum ErrorCode {

    // Generic
    INTERNAL_SERVER_ERROR("INTERNAL_SERVER_ERROR", "An unexpected error occurred", HttpStatus.INTERNAL_SERVER_ERROR),
    UNAUTHORIZED("UNAUTHORIZED", "User not authenticated", HttpStatus.UNAUTHORIZED),
    ACCESS_DENIED("ACCESS_DENIED", "Access denied", HttpStatus.FORBIDDEN),
    VALIDATION_FAILED("VALIDATION_FAILED", "Request validation failed", HttpStatus.BAD_REQUEST),
    RESOURCE_NOT_FOUND("RESOURCE_NOT_FOUND", "Resource not found", HttpStatus.NOT_FOUND),

    // Firebase
    FIREBASE_TOKEN_INVALID("FIREBASE_TOKEN_INVALID", "Invalid Firebase ID token", HttpStatus.UNAUTHORIZED),
    FIREBASE_TOKEN_EXPIRED("FIREBASE_TOKEN_EXPIRED", "Firebase ID token expired", HttpStatus.UNAUTHORIZED),
    FIREBASE_INIT_FAILED("FIREBASE_INIT_FAILED", "Firebase Admin SDK init failed", HttpStatus.INTERNAL_SERVER_ERROR),
    FIREBASE_OPERATION_FAILED("FIREBASE_OPERATION_FAILED", "Firebase operation failed", HttpStatus.INTERNAL_SERVER_ERROR),

    // User module
    USER_NOT_FOUND("USER_NOT_FOUND", "User not found", HttpStatus.NOT_FOUND),
    USER_DISABLED("USER_DISABLED", "User account is disabled", HttpStatus.FORBIDDEN),
    USER_ALREADY_EXISTS("USER_ALREADY_EXISTS", "User already exists", HttpStatus.CONFLICT),
    MSSV_ALREADY_EXISTS("MSSV_ALREADY_EXISTS", "Student ID (MSSV) is already registered", HttpStatus.CONFLICT),
    INVALID_ROLE("INVALID_ROLE", "Invalid role value", HttpStatus.BAD_REQUEST),
    CANNOT_CHANGE_ROLE("CANNOT_CHANGE_ROLE", "Role cannot be changed through this endpoint", HttpStatus.FORBIDDEN),
    ROLE_CONFLICT("ROLE_CONFLICT", "UID already registered with a different role", HttpStatus.CONFLICT),

    // Course module
    COURSE_NOT_FOUND("COURSE_NOT_FOUND", "Course not found", HttpStatus.NOT_FOUND),
    COURSE_CODE_DUPLICATE("COURSE_CODE_DUPLICATE", "Course code already exists for this semester and academic year", HttpStatus.CONFLICT),
    COURSE_NOT_LECTURER("COURSE_NOT_LECTURER", "Caller is not a lecturer of this course", HttpStatus.FORBIDDEN),
    ENROLLED_CLASS_INVALID("ENROLLED_CLASS_INVALID", "Enrolled class list is invalid", HttpStatus.BAD_REQUEST),
    LECTURER_INVALID("LECTURER_INVALID", "One or more lecturer ids do not reference a lecturer account", HttpStatus.BAD_REQUEST),

    // Topic module
    TOPIC_NOT_FOUND("TOPIC_NOT_FOUND", "Topic not found", HttpStatus.NOT_FOUND),
    TOPIC_FULL("TOPIC_FULL", "Topic has reached its maximum group capacity", HttpStatus.CONFLICT),
    TOPIC_HAS_ACTIVE_REGISTRATION("TOPIC_HAS_ACTIVE_REGISTRATION", "Topic still has active registrations", HttpStatus.CONFLICT),
    TOPIC_NOT_LECTURER_OWNER("TOPIC_NOT_LECTURER_OWNER", "Caller is not the lecturer owner of this topic", HttpStatus.FORBIDDEN),
    TOPIC_NOT_PENDING("TOPIC_NOT_PENDING", "Topic is not in pending state", HttpStatus.CONFLICT),
    TOPIC_COURSE_MISMATCH("TOPIC_COURSE_MISMATCH", "Topic does not belong to the given course", HttpStatus.BAD_REQUEST),
    TOPIC_CUSTOM_NOT_ALLOWED("TOPIC_CUSTOM_NOT_ALLOWED", "Course does not allow student-proposed custom topics", HttpStatus.FORBIDDEN),
    TOPIC_ATTACHMENT_NOT_FOUND("TOPIC_ATTACHMENT_NOT_FOUND", "Topic attachment not found", HttpStatus.NOT_FOUND),

    // Group module
    GROUP_NOT_FOUND("GROUP_NOT_FOUND", "Group not found", HttpStatus.NOT_FOUND),
    GROUP_INVITE_CODE_INVALID("GROUP_INVITE_CODE_INVALID", "Invalid invite code", HttpStatus.BAD_REQUEST),
    GROUP_SIZE_EXCEEDED("GROUP_SIZE_EXCEEDED", "Group has reached maximum size", HttpStatus.CONFLICT),
    GROUP_FULL("GROUP_FULL", "Group is full", HttpStatus.CONFLICT),
    ALREADY_IN_GROUP_OF_COURSE("ALREADY_IN_GROUP_OF_COURSE", "User already belongs to a group in this course", HttpStatus.CONFLICT),
    NOT_GROUP_LEADER("NOT_GROUP_LEADER", "Caller is not the group leader", HttpStatus.FORBIDDEN),
    NOT_GROUP_MEMBER("NOT_GROUP_MEMBER", "Caller is not a member of this group", HttpStatus.FORBIDDEN),
    LEADER_CANNOT_LEAVE("LEADER_CANNOT_LEAVE", "Leader cannot leave the group; transfer leadership first", HttpStatus.FORBIDDEN),
    CANNOT_TRANSFER_TO_NON_MEMBER("CANNOT_TRANSFER_TO_NON_MEMBER", "Cannot transfer leadership to a non-member", HttpStatus.BAD_REQUEST),
    GROUP_INVITE_CODE_EXISTS("GROUP_INVITE_CODE_EXISTS", "Invite code already exists, retry", HttpStatus.CONFLICT),
    GROUP_HAS_ACTIVE_REGISTRATION("GROUP_HAS_ACTIVE_REGISTRATION", "Group has an active or approved registration; complete or cancel it first", HttpStatus.CONFLICT),

    // Document module
    DOCUMENT_NOT_FOUND("DOCUMENT_NOT_FOUND", "Document not found", HttpStatus.NOT_FOUND),
    DOCUMENT_FILE_INVALID("DOCUMENT_FILE_INVALID", "Document file metadata is invalid", HttpStatus.BAD_REQUEST),

    // JoinRequest module
    JOIN_REQUEST_ALREADY_PENDING("JOIN_REQUEST_ALREADY_PENDING", "A pending join request already exists for this user", HttpStatus.CONFLICT),
    JOIN_REQUEST_NOT_FOUND("JOIN_REQUEST_NOT_FOUND", "Join request not found", HttpStatus.NOT_FOUND),
    JOIN_REQUEST_NOT_PENDING("JOIN_REQUEST_NOT_PENDING", "Join request is not in pending state", HttpStatus.CONFLICT),
    JOIN_REQUEST_ALREADY_EXISTS("JOIN_REQUEST_ALREADY_EXISTS", "User already has a join request for this group", HttpStatus.CONFLICT),

    // Registration module
    REGISTRATION_ALREADY_EXISTS("REGISTRATION_ALREADY_EXISTS", "Group already has an active or approved registration", HttpStatus.CONFLICT),
    REGISTRATION_NOT_FOUND("REGISTRATION_NOT_FOUND", "Registration not found", HttpStatus.NOT_FOUND),
    REGISTRATION_NOT_PENDING("REGISTRATION_NOT_PENDING", "Registration is not in pending state", HttpStatus.CONFLICT),
    REGISTRATION_TOPIC_CAPACITY_FULL("REGISTRATION_TOPIC_CAPACITY_FULL", "Topic has reached maximum group capacity", HttpStatus.CONFLICT),
    REGISTRATION_NOT_LECTURER("REGISTRATION_NOT_LECTURER", "Caller is not a lecturer of this course", HttpStatus.FORBIDDEN),

    // Task module
    TASK_NOT_FOUND("TASK_NOT_FOUND", "Task not found", HttpStatus.NOT_FOUND),
    TASK_ASSIGNEE_NOT_MEMBER("TASK_ASSIGNEE_NOT_MEMBER", "One or more assignees are not members of the group", HttpStatus.BAD_REQUEST),
    TASK_NOT_ASSIGNEE("TASK_NOT_ASSIGNEE", "Caller is neither the group leader nor an assignee of this task", HttpStatus.FORBIDDEN),
    TASK_INVALID_STATUS("TASK_INVALID_STATUS", "Invalid task status", HttpStatus.BAD_REQUEST),
    TASK_INVALID_PRIORITY("TASK_INVALID_PRIORITY", "Invalid task priority", HttpStatus.BAD_REQUEST),

    // PeerReview module
    PEER_REVIEW_ALREADY_EXISTS("PEER_REVIEW_ALREADY_EXISTS", "Peer review for this reviewee in this group already exists", HttpStatus.CONFLICT),
    PEER_REVIEW_NOT_FOUND("PEER_REVIEW_NOT_FOUND", "Peer review not found", HttpStatus.NOT_FOUND),
    CANNOT_REVIEW_SELF("CANNOT_REVIEW_SELF", "Cannot review yourself", HttpStatus.BAD_REQUEST),
    REVIEWEE_NOT_MEMBER("REVIEWEE_NOT_MEMBER", "Reviewee is not a member of the same group", HttpStatus.FORBIDDEN),
    PEER_REVIEW_GROUP_NOT_READY("PEER_REVIEW_GROUP_NOT_READY", "Peer review is only allowed after the group has registered a topic", HttpStatus.CONFLICT),

    // Friendship module
    FRIENDSHIP_ALREADY_EXISTS("FRIENDSHIP_ALREADY_EXISTS", "Friendship already exists between these users", HttpStatus.CONFLICT),
    FRIENDSHIP_NOT_FOUND("FRIENDSHIP_NOT_FOUND", "Friendship not found", HttpStatus.NOT_FOUND),
    FRIENDSHIP_NOT_PENDING("FRIENDSHIP_NOT_PENDING", "Friendship is not in pending state", HttpStatus.CONFLICT),
    CANNOT_FRIEND_SELF("CANNOT_FRIEND_SELF", "Cannot send a friend request to yourself", HttpStatus.BAD_REQUEST),
    NOT_FRIENDSHIP_RECEIVER("NOT_FRIENDSHIP_RECEIVER", "Only the receiver can accept or reject this friend request", HttpStatus.FORBIDDEN),
    NOT_FRIENDSHIP_PARTICIPANT("NOT_FRIENDSHIP_PARTICIPANT", "Caller is not part of this friendship", HttpStatus.FORBIDDEN),

    // Notification module
    NOTIFICATION_NOT_FOUND("NOTIFICATION_NOT_FOUND", "Notification not found", HttpStatus.NOT_FOUND),
    NOTIFICATION_ACCESS_DENIED("NOTIFICATION_ACCESS_DENIED", "Notification does not belong to current user", HttpStatus.FORBIDDEN),

    // Admin module
    LECTURER_EMAIL_EXISTS("LECTURER_EMAIL_EXISTS", "Email is already registered in Firebase Auth", HttpStatus.CONFLICT),
    INVALID_EXCEL_FORMAT("INVALID_EXCEL_FORMAT", "Uploaded file is not a valid Excel (.xlsx) file", HttpStatus.BAD_REQUEST),
    STUDENT_ROW_INVALID("STUDENT_ROW_INVALID", "One or more rows in the student list are invalid", HttpStatus.BAD_REQUEST),
    EXCEL_FILE_TOO_LARGE("EXCEL_FILE_TOO_LARGE", "Excel file exceeds 2MB size limit", HttpStatus.PAYLOAD_TOO_LARGE);

    private final String code;
    private final String message;
    private final HttpStatus httpStatus;

    ErrorCode(String code, String message, HttpStatus httpStatus) {
        this.code = code;
        this.message = message;
        this.httpStatus = httpStatus;
    }
}
