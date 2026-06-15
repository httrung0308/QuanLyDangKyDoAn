package com.doan.backend.security;

import com.doan.backend.common.enums.Role;
import lombok.Getter;
import lombok.RequiredArgsConstructor;

import java.security.Principal;

/**
 * Principal injected into SecurityContext by FirebaseAuthFilter.
 * Controllers access via {@code @AuthenticationPrincipal FirebaseUserPrincipal}.
 */
@Getter
@RequiredArgsConstructor
public class FirebaseUserPrincipal implements Principal {

    private final String uid;
    private final String email;
    private final Role role;

    @Override
    public String getName() {
        return uid;
    }
}
