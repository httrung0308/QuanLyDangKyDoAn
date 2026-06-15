package com.doan.backend.modules.user;

import com.doan.backend.IntegrationTestBase;
import com.doan.backend.modules.user.dto.request.RegisterUserRequest;
import com.fasterxml.jackson.databind.JsonNode;
import com.google.firebase.auth.FirebaseToken;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.test.web.servlet.MvcResult;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

class AuthRegisterFlowIT extends IntegrationTestBase {

    private static final String TEST_UID = "test-uid-123";
    private static final String TEST_EMAIL = "test@example.com";

    private void mockFirebaseToken(String uid, String email) throws Exception {
        FirebaseToken mockToken = Mockito.mock(FirebaseToken.class);
        when(mockToken.getUid()).thenReturn(uid);
        when(mockToken.getEmail()).thenReturn(email);
        when(firebaseAuth.verifyIdToken(anyString())).thenReturn(mockToken);
    }

    @Test
    void register_student_success() throws Exception {
        mockFirebaseToken(TEST_UID, TEST_EMAIL);

        RegisterUserRequest request = RegisterUserRequest.builder()
                .mssv("2001000001")
                .displayName("Test Student")
                .dob(LocalDate.of(2002, 5, 15))
                .faculty("Computer Science")
                .className("K63")
                .academicYear("2020-2024")
                .idToken("valid-firebase-token")
                .build();

        MvcResult result = mockMvc.perform(post("/api/v1/users/register")
                        .contentType("application/json")
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("success"))
                .andExpect(jsonPath("$.data.mssv").value("2001000001"))
                .andExpect(jsonPath("$.data.displayName").value("Test Student"))
                .andReturn();

        JsonNode responseNode = objectMapper.readTree(result.getResponse().getContentAsString());
        assertThat(responseNode.get("data").get("mssv").asText()).isEqualTo("2001000001");
    }

    @Test
    void register_idempotent_upsert_same_uid() throws Exception {
        mockFirebaseToken(TEST_UID, TEST_EMAIL);

        // First registration
        RegisterUserRequest request1 = RegisterUserRequest.builder()
                .mssv("2001000002")
                .displayName("First Name")
                .dob(LocalDate.of(2002, 1, 1))
                .faculty("Computer Science")
                .className("K63")
                .academicYear("2020-2024")
                .idToken("valid-firebase-token")
                .build();

        mockMvc.perform(post("/api/v1/users/register")
                        .contentType("application/json")
                        .content(objectMapper.writeValueAsString(request1)))
                .andExpect(status().isOk());

        // Second registration with same uid - should update
        RegisterUserRequest request2 = RegisterUserRequest.builder()
                .mssv("2001000002")
                .displayName("Updated Name")
                .dob(LocalDate.of(2002, 1, 1))
                .faculty("Computer Science")
                .className("K63")
                .academicYear("2020-2024")
                .idToken("valid-firebase-token")
                .build();

        mockMvc.perform(post("/api/v1/users/register")
                        .contentType("application/json")
                        .content(objectMapper.writeValueAsString(request2)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.displayName").value("Updated Name"));
    }

    @Test
    void get_me_returns_current_user() throws Exception {
        mockFirebaseToken(TEST_UID, TEST_EMAIL);

        // Register first
        RegisterUserRequest request = RegisterUserRequest.builder()
                .mssv("2001000003")
                .displayName("Me User")
                .dob(LocalDate.of(2002, 3, 20))
                .faculty("Computer Science")
                .className("K63")
                .academicYear("2020-2024")
                .idToken("valid-firebase-token")
                .build();

        mockMvc.perform(post("/api/v1/users/register")
                        .contentType("application/json")
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk());

        // GET /me
        mockMvc.perform(get("/api/v1/users/me")
                        .header("Authorization", "Bearer valid-firebase-token"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("success"))
                .andExpect(jsonPath("$.data.mssv").value("2001000003"))
                .andExpect(jsonPath("$.data.displayName").value("Me User"));
    }
}