package com.doan.backend.modules.topic.service;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.topic.dto.request.CreateTopicRequest;
import com.doan.backend.modules.topic.dto.request.TopicImportRowRequest;
import com.doan.backend.modules.topic.dto.request.TopicImportRowsRequest;
import com.doan.backend.modules.topic.dto.response.TopicImportPreviewResponse;
import com.doan.backend.modules.topic.dto.response.TopicImportResponse;
import com.doan.backend.modules.topic.entity.TopicDifficulty;
import com.doan.backend.security.FirebaseUserPrincipal;
import lombok.RequiredArgsConstructor;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.ss.usermodel.WorkbookFactory;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class TopicExcelUploadService {
    private static final long MAX_FILE_SIZE = 2 * 1024 * 1024;
    private static final String[] HEADERS = {
            "Tên đề tài", "Mô tả", "Công nghệ", "Độ khó", "Số nhóm tối đa"
    };

    private final TopicService topicService;
    private final CourseService courseService;
    private final DataFormatter formatter = new DataFormatter();

    public byte[] buildTemplate() {
        try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            var sheet = workbook.createSheet("topics");
            Row header = sheet.createRow(0);
            for (int i = 0; i < HEADERS.length; i++) {
                header.createCell(i).setCellValue(HEADERS[i]);
                sheet.autoSizeColumn(i);
            }
            Row sample = sheet.createRow(1);
            sample.createCell(0).setCellValue("Ứng dụng quản lý đồ án");
            sample.createCell(1).setCellValue("Mô tả mục tiêu, phạm vi và sản phẩm cần nộp");
            sample.createCell(2).setCellValue("React, Spring Boot, PostgreSQL");
            sample.createCell(3).setCellValue("medium");
            sample.createCell(4).setCellValue(3);
            workbook.write(output);
            return output.toByteArray();
        } catch (IOException e) {
            throw new AppException(ErrorCode.INTERNAL_SERVER_ERROR, "Cannot create topic template", e);
        }
    }

    @Transactional
    public TopicImportResponse upload(UUID courseId, MultipartFile file, FirebaseUserPrincipal principal) {
        validateFile(file);
        CourseResponse course = courseService.get(courseId, principal);
        String adminLecturerId = resolveAdminLecturerId(course, principal);
        ParsedTopics parsed = parseFile(file, adminLecturerId);
        return saveRows(courseId, parsed.rows(), parsed.failedRows(), principal);
    }

    public TopicImportPreviewResponse preview(MultipartFile file) {
        ParsedTopics parsed = parseFile(file, null);
        return TopicImportPreviewResponse.builder()
                .rows(parsed.rows().stream().map(this::toRowRequest).toList())
                .failedRows(parsed.failedRows())
                .build();
    }

    @Transactional
    public TopicImportResponse importRows(UUID courseId, TopicImportRowsRequest request, FirebaseUserPrincipal principal) {
        CourseResponse course = courseService.get(courseId, principal);
        String adminLecturerId = resolveAdminLecturerId(course, principal);
        List<TopicImportRowRequest> rows = request == null || request.getRows() == null
                ? List.of()
                : request.getRows();
        ParsedTopics parsed = parseRequests(rows, adminLecturerId);
        return saveRows(courseId, parsed.rows(), parsed.failedRows(), principal);
    }

    private TopicImportResponse saveRows(UUID courseId, List<CreateTopicRequest> rows, List<String> failedRows, FirebaseUserPrincipal principal) {
        if (!failedRows.isEmpty()) {
            return TopicImportResponse.builder()
                    .successCount(0)
                    .failedCount(failedRows.size())
                    .failedRows(failedRows)
                    .build();
        }
        rows.forEach(row -> topicService.create(courseId, row, principal));
        return TopicImportResponse.builder()
                .successCount(rows.size())
                .failedCount(0)
                .failedRows(List.of())
                .build();
    }

    private ParsedTopics parseFile(MultipartFile file, String adminLecturerId) {
        validateFile(file);
        List<String> failedRows = new ArrayList<>();
        List<CreateTopicRequest> rows = new ArrayList<>();
        try (Workbook workbook = WorkbookFactory.create(file.getInputStream())) {
            var sheet = workbook.getSheetAt(0);
            for (int i = 1; i <= sheet.getLastRowNum(); i++) {
                Row row = sheet.getRow(i);
                if (row == null || isBlankRow(row)) continue;
                parseRow(row, i + 1, adminLecturerId, failedRows).ifPresent(rows::add);
            }
        } catch (IOException e) {
            throw new AppException(ErrorCode.INVALID_EXCEL_FORMAT, "Cannot read Excel file: " + e.getMessage());
        }
        if (rows.isEmpty() && failedRows.isEmpty()) {
            failedRows.add("File không có dòng đề tài hợp lệ");
        }
        return new ParsedTopics(rows, failedRows);
    }

    private ParsedTopics parseRequests(List<TopicImportRowRequest> sourceRows, String adminLecturerId) {
        List<String> failedRows = new ArrayList<>();
        List<CreateTopicRequest> rows = new ArrayList<>();
        for (int i = 0; i < sourceRows.size(); i++) {
            TopicImportRowRequest source = sourceRows.get(i);
            parseRequestRow(source, i + 1, adminLecturerId, failedRows).ifPresent(rows::add);
        }
        if (rows.isEmpty() && failedRows.isEmpty()) {
            failedRows.add("Danh sách đề tài rỗng");
        }
        return new ParsedTopics(rows, failedRows);
    }

    private java.util.Optional<CreateTopicRequest> parseRow(
            Row row, int rowNumber, String adminLecturerId, List<String> failedRows) {
        String title = read(row, 0);
        String difficulty = normalizeDifficulty(read(row, 3));
        Integer maxGroups = parseMaxGroups(read(row, 4), rowNumber, failedRows);
        if (title == null || title.isBlank()) failedRows.add("Dòng " + rowNumber + ": Tên đề tài là bắt buộc");
        if (difficulty == null) failedRows.add("Dòng " + rowNumber + ": Độ khó phải là easy, medium hoặc hard");
        if (maxGroups == null) return java.util.Optional.empty();
        if (!failedRows.isEmpty() && failedRows.get(failedRows.size() - 1).startsWith("Dòng " + rowNumber + ":")) {
            return java.util.Optional.empty();
        }
        return java.util.Optional.of(CreateTopicRequest.builder()
                .title(title.trim())
                .description(read(row, 1))
                .technologies(splitTechnologies(read(row, 2)))
                .difficulty(difficulty)
                .maxGroups(maxGroups)
                .lecturerId(adminLecturerId)
                .build());
    }

    private java.util.Optional<CreateTopicRequest> parseRequestRow(
            TopicImportRowRequest row, int rowNumber, String adminLecturerId, List<String> failedRows) {
        String title = row == null ? null : row.getTitle();
        String difficulty = normalizeDifficulty(row == null ? null : row.getDifficulty());
        Integer maxGroups = row == null ? null : row.getMaxGroups();
        int before = failedRows.size();
        if (title == null || title.isBlank()) failedRows.add("Dòng " + rowNumber + ": Tên đề tài là bắt buộc");
        if (difficulty == null) failedRows.add("Dòng " + rowNumber + ": Độ khó phải là easy, medium hoặc hard");
        if (maxGroups == null || maxGroups < 1) failedRows.add("Dòng " + rowNumber + ": Số nhóm tối đa phải là số nguyên >= 1");
        if (failedRows.size() > before) return java.util.Optional.empty();
        return java.util.Optional.of(CreateTopicRequest.builder()
                .title(title.trim())
                .description(row.getDescription())
                .technologies(splitTechnologies(row.getTechnologies()))
                .difficulty(difficulty)
                .maxGroups(maxGroups)
                .lecturerId(adminLecturerId)
                .build());
    }

    private TopicImportRowRequest toRowRequest(CreateTopicRequest request) {
        TopicImportRowRequest row = new TopicImportRowRequest();
        row.setTitle(request.getTitle());
        row.setDescription(request.getDescription());
        row.setTechnologies(String.join(", ", request.getTechnologies()));
        row.setDifficulty(request.getDifficulty());
        row.setMaxGroups(request.getMaxGroups());
        return row;
    }

    private void validateFile(MultipartFile file) {
        if (file == null || file.isEmpty()) throw new AppException(ErrorCode.INVALID_EXCEL_FORMAT, "File is empty");
        if (file.getSize() > MAX_FILE_SIZE) throw new AppException(ErrorCode.EXCEL_FILE_TOO_LARGE);
        String filename = file.getOriginalFilename();
        if (filename == null || (!filename.endsWith(".xlsx") && !filename.endsWith(".xls"))) {
            throw new AppException(ErrorCode.INVALID_EXCEL_FORMAT);
        }
    }

    private String resolveAdminLecturerId(CourseResponse course, FirebaseUserPrincipal principal) {
        if (principal.getRole() != Role.ADMIN) return null;
        if (course.getLecturerIds() == null || course.getLecturerIds().isEmpty()) {
            throw new AppException(ErrorCode.LECTURER_INVALID, "Course has no lecturer to own imported topics");
        }
        return course.getLecturerIds().get(0);
    }

    private boolean isBlankRow(Row row) {
        for (int i = 0; i < HEADERS.length; i++) {
            String value = read(row, i);
            if (value != null && !value.isBlank()) return false;
        }
        return true;
    }

    private String read(Row row, int index) {
        String value = formatter.formatCellValue(row.getCell(index));
        return value == null || value.isBlank() ? null : value.trim();
    }

    private String normalizeDifficulty(String raw) {
        if (raw == null || raw.isBlank()) return null;
        String value = raw.trim().toLowerCase(Locale.ROOT);
        if (List.of(TopicDifficulty.EASY, "dễ", "de").contains(value)) return TopicDifficulty.EASY;
        if (List.of(TopicDifficulty.MEDIUM, "trung bình", "trung binh").contains(value)) return TopicDifficulty.MEDIUM;
        if (List.of(TopicDifficulty.HARD, "khó", "kho").contains(value)) return TopicDifficulty.HARD;
        return null;
    }

    private Integer parseMaxGroups(String raw, int rowNumber, List<String> failedRows) {
        if (raw == null || raw.isBlank()) {
            failedRows.add("Dòng " + rowNumber + ": Số nhóm tối đa là bắt buộc");
            return null;
        }
        try {
            int value = Integer.parseInt(raw);
            if (value < 1) throw new NumberFormatException();
            return value;
        } catch (NumberFormatException e) {
            failedRows.add("Dòng " + rowNumber + ": Số nhóm tối đa phải là số nguyên >= 1");
            return null;
        }
    }

    private List<String> splitTechnologies(String raw) {
        if (raw == null || raw.isBlank()) return new ArrayList<>();
        return Arrays.stream(raw.split("[,;]"))
                .map(String::trim)
                .filter(value -> !value.isBlank())
                .distinct()
                .toList();
    }

    private record ParsedTopics(List<CreateTopicRequest> rows, List<String> failedRows) {}
}
