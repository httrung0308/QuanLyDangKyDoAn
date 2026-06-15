package com.doan.backend.modules.admin.service.impl;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.admin.dto.request.StudentRosterImportRequest;
import com.doan.backend.modules.admin.dto.request.StudentRosterRowRequest;
import com.doan.backend.modules.admin.dto.response.StudentListUploadResponse;
import com.doan.backend.modules.admin.dto.response.StudentRosterPreviewResponse;
import com.doan.backend.modules.admin.service.AdminStudentListService;
import com.doan.backend.modules.course.entity.CourseEntity;
import com.doan.backend.modules.course.repository.CourseRepository;
import com.doan.backend.modules.group.entity.GroupMemberEntity;
import com.doan.backend.modules.group.entity.GroupMemberRole;
import com.doan.backend.modules.group.repository.GroupMemberRepository;
import com.doan.backend.modules.group.repository.GroupRepository;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.repository.UserRepository;
import com.doan.backend.modules.user.service.UserService;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseAuthException;
import com.google.firebase.auth.UserRecord;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class AdminStudentListServiceImpl implements AdminStudentListService {
    private static final long MAX_FILE_SIZE = 2 * 1024 * 1024;
    private final DataFormatter dataFormatter = new DataFormatter();
    private final UserRepository userRepository;
    private final CourseRepository courseRepository;
    private final GroupRepository groupRepository;
    private final GroupMemberRepository groupMemberRepository;
    private final UserService userService;
    private final FirebaseAuth firebaseAuth;
    private final FirebaseStatusSyncQueueService firebaseStatusSyncQueueService;
    @Override
    @Transactional
    public StudentListUploadResponse uploadStudentList(UUID courseId, MultipartFile file, String mode) {
        boolean replaceMode = isReplaceMode(mode);
        CourseEntity course = courseRepository.findById(courseId)
                .orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));
        ParsedRoster parsed = parseFile(file);
        if (!parsed.failedRows().isEmpty()) {
            return uploadResponse(0, parsed.failedRows());
        }
        return saveRows(courseId, course, parsed.validRows(), replaceMode);
    }

    @Override
    public StudentRosterPreviewResponse previewStudentList(MultipartFile file) {
        ParsedRoster parsed = parseFile(file);
        return StudentRosterPreviewResponse.builder()
                .rows(parsed.validRows().stream().map(this::toRequest).toList())
                .failedRows(parsed.failedRows())
                .build();
    }

    @Override
    @Transactional
    public StudentListUploadResponse importStudentRows(UUID courseId, StudentRosterImportRequest request, String mode) {
        boolean replaceMode = isReplaceMode(mode);
        CourseEntity course = courseRepository.findById(courseId)
                .orElseThrow(() -> new AppException(ErrorCode.COURSE_NOT_FOUND));
        List<StudentRosterRowRequest> rows = request == null || request.getRows() == null
                ? List.of()
                : request.getRows();
        ParsedRoster parsed = parseRequests(rows);
        if (!parsed.failedRows().isEmpty()) {
            return uploadResponse(0, parsed.failedRows());
        }
        return saveRows(courseId, course, parsed.validRows(), replaceMode);
    }

    private ParsedRoster parseFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new AppException(ErrorCode.INVALID_EXCEL_FORMAT, "File is empty");
        }
        if (file.getSize() > MAX_FILE_SIZE) {
            throw new AppException(ErrorCode.EXCEL_FILE_TOO_LARGE);
        }
        String contentType = file.getContentType();
        if (contentType == null || (!contentType.contains("spreadsheet") && !contentType.contains("excel")
                && !contentType.contains("openxmlformats"))) {
            throw new AppException(ErrorCode.INVALID_EXCEL_FORMAT,
                    "File must be .xls or .xlsx");
        }
        String filename = file.getOriginalFilename();
        if (filename == null || (!filename.endsWith(".xlsx") && !filename.endsWith(".xls"))) {
            throw new AppException(ErrorCode.INVALID_EXCEL_FORMAT);
        }
        List<String> failedRows = new ArrayList<>();
        List<StudentRosterRow> validRows = new ArrayList<>();
        var uniqueMssv = new java.util.HashSet<String>();
        try (Workbook workbook = WorkbookFactory.create(file.getInputStream())) {
            Sheet sheet = workbook.getSheetAt(0);
            for (int i = 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null) continue;
                String mssv = readCell(row.getCell(0));
                String fullName = readCell(row.getCell(1));
                String className = readCell(row.getCell(2));
                if (mssv == null || mssv.isBlank()) {
                    failedRows.add("Row " + (i + 1) + ": MSSV is required");
                    continue;
                }
                String normalized = mssv.trim();
                if (!uniqueMssv.add(normalized)) {
                    failedRows.add("Row " + (i + 1) + ": Duplicate MSSV " + normalized);
                    continue;
                }
                validRows.add(new StudentRosterRow(normalized, fullName, className));
            }
        } catch (IOException e) {
            throw new AppException(ErrorCode.INVALID_EXCEL_FORMAT, "Cannot read Excel file: " + e.getMessage());
        }
        return new ParsedRoster(validRows, failedRows);
    }

    private ParsedRoster parseRequests(List<StudentRosterRowRequest> rows) {
        List<String> failedRows = new ArrayList<>();
        List<StudentRosterRow> validRows = new ArrayList<>();
        var uniqueMssv = new java.util.HashSet<String>();
        for (int i = 0; i < rows.size(); i++) {
            StudentRosterRowRequest row = rows.get(i);
            String mssv = row == null ? null : row.getMssv();
            if (mssv == null || mssv.isBlank()) {
                failedRows.add("Dòng " + (i + 1) + ": MSSV là bắt buộc");
                continue;
            }
            String normalized = mssv.trim();
            if (!uniqueMssv.add(normalized)) {
                failedRows.add("Dòng " + (i + 1) + ": Trùng MSSV " + normalized);
                continue;
            }
            validRows.add(new StudentRosterRow(normalized,
                    row.getFullName() == null ? null : row.getFullName().trim(),
                    row.getClassName() == null ? null : row.getClassName().trim()));
        }
        if (validRows.isEmpty() && failedRows.isEmpty()) {
            failedRows.add("Danh sách sinh viên rỗng");
        }
        return new ParsedRoster(validRows, failedRows);
    }

    private StudentListUploadResponse saveRows(UUID courseId, CourseEntity course, List<StudentRosterRow> validRows, boolean replaceMode) {
        for (StudentRosterRow row : validRows) {
            userService.upsertStudentRoster(null, row.mssv(), row.fullName(), row.className(), courseId);
        }
        course.setEnrolledMssv(resolveRoster(course.getEnrolledMssv(), validRows, replaceMode));
        courseRepository.save(course);
        return uploadResponse(validRows.size(), List.of());
    }

    private StudentListUploadResponse uploadResponse(int successCount, List<String> failedRows) {
        return StudentListUploadResponse.builder()
                .successCount(successCount)
                .failedCount(failedRows.size())
                .failedRows(failedRows)
                .build();
    }

    private StudentRosterRowRequest toRequest(StudentRosterRow row) {
        StudentRosterRowRequest request = new StudentRosterRowRequest();
        request.setMssv(row.mssv());
        request.setFullName(row.fullName());
        request.setClassName(row.className());
        return request;
    }

    public StudentListUploadResponse uploadStudentList(UUID courseId, MultipartFile file) {
        return uploadStudentList(courseId, file, "append");
    }

    private boolean isReplaceMode(String mode) {
        String normalized = mode == null ? "append" : mode.trim().toLowerCase(Locale.ROOT);
        if ("append".equals(normalized)) {
            return false;
        }
        if ("replace".equals(normalized)) {
            return true;
        }
        throw new AppException(ErrorCode.VALIDATION_FAILED, "Upload mode must be append or replace");
    }

    private List<String> resolveRoster(List<String> currentMssv, List<StudentRosterRow> validRows, boolean replaceMode) {
        LinkedHashSet<String> roster = new LinkedHashSet<>();
        if (!replaceMode && currentMssv != null) {
            currentMssv.stream()
                    .filter(value -> value != null && !value.isBlank())
                    .map(String::trim)
                    .forEach(roster::add);
        }
        validRows.stream()
                .map(StudentRosterRow::mssv)
                .filter(value -> value != null && !value.isBlank())
                .map(String::trim)
                .forEach(roster::add);
        return new ArrayList<>(roster);
    }

    private record StudentRosterRow(String mssv, String fullName, String className) {}
    private record ParsedRoster(List<StudentRosterRow> validRows, List<String> failedRows) {}
    @Override
    @Transactional
    public void disableUser(String uid) {
        UserEntity user = userRepository.findByIdForUpdate(uid)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        updateFirebaseStatus(uid, true);
        registerFirebaseStatusRollback(uid, false);
        user.setIsActive(false);
        userRepository.save(user);
        if (user.getRole() == Role.STUDENT) {
            promoteNextLeaderIfNeeded(uid);
        }
        log.info("Admin disabled user uid={}", uid);
    }

    @Override
    @Transactional
    public void enableUser(String uid) {
        userRepository.findByIdForUpdate(uid)
                .orElseThrow(() -> new AppException(ErrorCode.USER_NOT_FOUND));
        updateFirebaseStatus(uid, false);
        registerFirebaseStatusRollback(uid, true);
        userService.setActive(uid, true);
        log.info("Admin enabled user uid={}", uid);
    }
    private void updateFirebaseStatus(String uid, boolean disabled) {
        try {
            firebaseAuth.updateUser(new UserRecord.UpdateRequest(uid).setDisabled(disabled));
        } catch (FirebaseAuthException e) {
            log.error("Firebase status update failed for uid={}: {}", uid, e.getMessage());
            throw new AppException(ErrorCode.FIREBASE_OPERATION_FAILED);
        }
    }
    private void registerFirebaseStatusRollback(String uid, boolean disabled) {
        if (!TransactionSynchronizationManager.isSynchronizationActive()) return;
        TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
            @Override
            public void afterCompletion(int status) {
                if (status != STATUS_ROLLED_BACK) return;
                firebaseStatusSyncQueueService.enqueue(uid, disabled,
                        "Database rollback after Firebase status update");
                log.warn("Queued Firebase status reconciliation for uid={} after rollback", uid);
            }
        });
    }
    private void promoteNextLeaderIfNeeded(String leaderId) {
        var groups = groupRepository.findByLeaderId(leaderId);
        for (var group : groups) {
            List<GroupMemberEntity> members = groupMemberRepository
                    .findByGroupIdOrderByJoinedAtAsc(group.getId());
            Optional<GroupMemberEntity> nextLeader = members.stream()
                    .filter(m -> !leaderId.equals(m.getUserId()))
                    .findFirst();
            if (nextLeader.isPresent()) {
                GroupMemberEntity newLeader = nextLeader.get();
                newLeader.setRole(GroupMemberRole.LEADER);
                groupMemberRepository.save(newLeader);
                var oldLeaderMember = members.stream()
                        .filter(m -> leaderId.equals(m.getUserId()))
                        .findFirst();
                if (oldLeaderMember.isPresent()) {
                    oldLeaderMember.get().setRole(GroupMemberRole.MEMBER);
                    groupMemberRepository.save(oldLeaderMember.get());
                }
                group.setLeaderId(newLeader.getUserId());
                groupRepository.save(group);
                log.info("Auto-promoted uid={} to leader of group {}", newLeader.getUserId(), group.getId());
            }
        }
    }
    private String readCell(org.apache.poi.ss.usermodel.Cell cell) {
        if (cell == null) return null;
        if (cell.getCellType() == CellType.STRING) return cell.getStringCellValue().trim();
        if (cell.getCellType() == CellType.NUMERIC) return dataFormatter.formatCellValue(cell);
        return null;
    }
}
