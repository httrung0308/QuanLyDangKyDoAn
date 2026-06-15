package com.doan.backend.modules.topic;

import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.course.dto.response.CourseResponse;
import com.doan.backend.modules.course.service.CourseService;
import com.doan.backend.modules.topic.dto.request.CreateTopicRequest;
import com.doan.backend.modules.topic.service.TopicExcelUploadService;
import com.doan.backend.modules.topic.service.TopicService;
import com.doan.backend.security.FirebaseUserPrincipal;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.mock.web.MockMultipartFile;

import java.io.ByteArrayOutputStream;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TopicExcelUploadServiceTest {

    @Mock
    private TopicService topicService;
    @Mock
    private CourseService courseService;

    @Test
    void upload_validWorkbookCreatesTopicsForLecturer() throws Exception {
        UUID courseId = UUID.randomUUID();
        FirebaseUserPrincipal lecturer = new FirebaseUserPrincipal("lecturer-1", "lecturer@test.com", Role.LECTURER);
        when(courseService.get(courseId, lecturer)).thenReturn(CourseResponse.builder()
                .lecturerIds(List.of("lecturer-1"))
                .build());

        TopicExcelUploadService service = new TopicExcelUploadService(topicService, courseService);
        var response = service.upload(courseId, workbookFile(List.of(
                row("Đề tài A", "Mô tả A", "React, Spring Boot", "medium", "2"),
                row("Đề tài B", "", "Flutter; Firebase", "khó", "1")
        )), lecturer);

        assertThat(response.getSuccessCount()).isEqualTo(2);
        ArgumentCaptor<CreateTopicRequest> request = ArgumentCaptor.forClass(CreateTopicRequest.class);
        verify(topicService, org.mockito.Mockito.times(2)).create(org.mockito.Mockito.eq(courseId), request.capture(), org.mockito.Mockito.eq(lecturer));
        assertThat(request.getAllValues()).extracting(CreateTopicRequest::getTitle)
                .containsExactly("Đề tài A", "Đề tài B");
        assertThat(request.getAllValues().get(0).getTechnologies()).containsExactly("React", "Spring Boot");
        assertThat(request.getAllValues().get(1).getDifficulty()).isEqualTo("hard");
    }

    @Test
    void upload_invalidWorkbookDoesNotCreatePartialTopics() throws Exception {
        UUID courseId = UUID.randomUUID();
        FirebaseUserPrincipal lecturer = new FirebaseUserPrincipal("lecturer-1", "lecturer@test.com", Role.LECTURER);
        when(courseService.get(courseId, lecturer)).thenReturn(CourseResponse.builder().build());

        TopicExcelUploadService service = new TopicExcelUploadService(topicService, courseService);
        var response = service.upload(courseId, workbookFile(List.of(
                row("Đề tài hợp lệ", "", "React", "easy", "1"),
                row("", "", "Spring", "unknown", "0")
        )), lecturer);

        assertThat(response.getSuccessCount()).isZero();
        assertThat(response.getFailedRows()).hasSize(3);
        verify(topicService, never()).create(org.mockito.Mockito.any(), org.mockito.Mockito.any(), org.mockito.Mockito.any());
    }

    @Test
    void upload_adminTopicsUseAssignedCourseLecturer() throws Exception {
        UUID courseId = UUID.randomUUID();
        FirebaseUserPrincipal admin = new FirebaseUserPrincipal("admin", "admin@test.com", Role.ADMIN);
        when(courseService.get(courseId, admin)).thenReturn(CourseResponse.builder()
                .lecturerIds(List.of("lecturer-1"))
                .build());

        TopicExcelUploadService service = new TopicExcelUploadService(topicService, courseService);
        service.upload(courseId, workbookFile(List.of(row("Đề tài A", "", "", "medium", "1"))), admin);

        ArgumentCaptor<CreateTopicRequest> request = ArgumentCaptor.forClass(CreateTopicRequest.class);
        verify(topicService).create(org.mockito.Mockito.eq(courseId), request.capture(), org.mockito.Mockito.eq(admin));
        assertThat(request.getValue().getLecturerId()).isEqualTo("lecturer-1");
    }

    private MockMultipartFile workbookFile(List<List<String>> rows) throws Exception {
        try (XSSFWorkbook workbook = new XSSFWorkbook(); ByteArrayOutputStream output = new ByteArrayOutputStream()) {
            var sheet = workbook.createSheet();
            sheet.createRow(0).createCell(0).setCellValue("Tên đề tài");
            for (int i = 0; i < rows.size(); i++) {
                var sheetRow = sheet.createRow(i + 1);
                List<String> values = rows.get(i);
                for (int col = 0; col < values.size(); col++) {
                    sheetRow.createCell(col).setCellValue(values.get(col));
                }
            }
            workbook.write(output);
            return new MockMultipartFile("file", "topics.xlsx",
                    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                    output.toByteArray());
        }
    }

    private List<String> row(String title, String description, String technologies, String difficulty, String maxGroups) {
        return List.of(title, description, technologies, difficulty, maxGroups);
    }
}
