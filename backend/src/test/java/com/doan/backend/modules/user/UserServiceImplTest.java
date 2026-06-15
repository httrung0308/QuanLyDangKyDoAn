package com.doan.backend.modules.user;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.firebase.FirebaseAuthService;
import com.doan.backend.modules.user.dto.response.UserSummaryResponse;
import com.doan.backend.modules.user.entity.UserEntity;
import com.doan.backend.modules.user.mapper.UserMapper;
import com.doan.backend.modules.user.repository.UserRepository;
import com.doan.backend.modules.user.service.impl.UserServiceImpl;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;

import java.util.List;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class UserServiceImplTest {

    @Mock
    private UserRepository userRepository;
    @Mock
    private UserMapper userMapper;
    @Mock
    private FirebaseAuthService firebaseAuthService;

    @InjectMocks
    private UserServiceImpl userService;

    @Test
    void searchActiveUsers_blankQuery_throwsValidationAndDoesNotQuery() {
        assertThatThrownBy(() -> userService.searchActiveUsers(" ", "current-user", PageRequest.of(0, 20)))
                .isInstanceOf(AppException.class)
                .satisfies(e -> assertThat(((AppException) e).getErrorCode())
                        .isEqualTo(ErrorCode.VALIDATION_FAILED));

        verifyNoInteractions(userRepository);
    }

    @Test
    void searchActiveUsers_returnsPublicSummariesWithoutActiveFlag() {
        UserEntity entity = UserEntity.builder()
                .id("other-user")
                .email("other@test.com")
                .displayName("Other User")
                .role(Role.STUDENT)
                .isActive(true)
                .build();
        UserSummaryResponse summary = UserSummaryResponse.builder()
                .id("other-user")
                .email("other@test.com")
                .displayName("Other User")
                .role(Role.STUDENT)
                .isActive(true)
                .build();
        PageRequest pageable = PageRequest.of(0, 20);

        when(userRepository.searchActiveUsers("other", "current-user", pageable))
                .thenReturn(new PageImpl<>(List.of(entity), pageable, 1));
        when(userMapper.toSummary(entity)).thenReturn(summary);

        Page<UserSummaryResponse> result =
                userService.searchActiveUsers(" other ", "current-user", pageable);

        assertThat(result.getContent()).hasSize(1);
        assertThat(result.getContent().get(0).getId()).isEqualTo("other-user");
        assertThat(result.getContent().get(0).getIsActive()).isNull();
        verify(userRepository).searchActiveUsers("other", "current-user", pageable);
    }
}
