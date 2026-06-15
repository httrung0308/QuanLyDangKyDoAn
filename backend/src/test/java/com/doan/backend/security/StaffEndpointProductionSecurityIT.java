package com.doan.backend.security;

import com.doan.backend.IntegrationTestBase;
import com.doan.backend.common.enums.Role;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.repository.UserRepository;
import com.google.firebase.auth.FirebaseToken;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.beans.factory.annotation.Autowired;

import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class StaffEndpointProductionSecurityIT extends IntegrationTestBase {

    @Autowired
    private UserRepository userRepository;

    @Test
    void adminEndpoint_rejectsMissingBearerToken() throws Exception {
        mockMvc.perform(get("/api/v1/admin/dashboard/stats"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
    }

    @Test
    void adminEndpoint_rejectsAuthenticatedStudent() throws Exception {
        seedUser("security-student", Role.STUDENT, true);
        mockToken("security-student");

        mockMvc.perform(get("/api/v1/admin/dashboard/stats")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("ACCESS_DENIED"));
    }

    @Test
    void student_cannotApproveTopics() throws Exception {
        seedUser("security-topic-student", Role.STUDENT, true);
        mockToken("security-topic-student");

        mockMvc.perform(patch("/api/v1/topics/" + java.util.UUID.randomUUID() + "/approve")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("ACCESS_DENIED"));
    }

    @Test
    void adminEndpoint_rejectsDisabledAdmin() throws Exception {
        seedUser("security-disabled-admin", Role.ADMIN, false);
        mockToken("security-disabled-admin");

        mockMvc.perform(get("/api/v1/admin/dashboard/stats")
                        .header("Authorization", "Bearer token"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
    }

    private void seedUser(String uid, Role role, boolean active) {
        userRepository.save(UserEntity.builder()
                .id(uid)
                .email(uid + "@test.com")
                .displayName(uid)
                .role(role)
                .faculty("Computer Science")
                .isActive(active)
                .mustChangePassword(false)
                .build());
    }

    private void mockToken(String uid) {
        try {
            FirebaseToken token = Mockito.mock(FirebaseToken.class);
            when(token.getUid()).thenReturn(uid);
            when(token.getEmail()).thenReturn(uid + "@test.com");
            when(firebaseAuth.verifyIdToken(anyString())).thenReturn(token);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
