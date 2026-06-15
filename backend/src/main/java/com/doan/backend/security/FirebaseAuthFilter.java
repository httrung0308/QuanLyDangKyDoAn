package com.doan.backend.security;

import com.doan.backend.common.enums.Role;
import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.doan.backend.firebase.FirebaseAuthService;
import com.doan.backend.modules.user.service.UserService;
import com.google.firebase.auth.FirebaseToken;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

@Slf4j
@Component
public class FirebaseAuthFilter extends OncePerRequestFilter {

    private final FirebaseAuthService firebaseAuthService;
    private final UserService userService;

    public FirebaseAuthFilter(FirebaseAuthService firebaseAuthService, UserService userService) {
        this.firebaseAuthService = firebaseAuthService;
        this.userService = userService;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = request.getRequestURI();
        return path.startsWith("/actuator")
                || path.startsWith("/swagger-ui")
                || path.startsWith("/v3/api-docs");
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain) throws ServletException, IOException {
        String header = request.getHeader("Authorization");
        if (header == null || !header.startsWith("Bearer ")) {
            filterChain.doFilter(request, response);
            return;
        }

        String idToken = header.substring(7).trim();
        try {
            FirebaseToken decoded = firebaseAuthService.verifyIdToken(idToken);
            String uid = decoded.getUid();

            // DB is authorization source of truth. Firebase claim is only a client hint.
            Role role = resolveRole(uid);

            FirebaseUserPrincipal principal = new FirebaseUserPrincipal(uid, decoded.getEmail(), role);
            var authorities = java.util.List.of(new SimpleGrantedAuthority("ROLE_" + role.name()));
            var auth = new UsernamePasswordAuthenticationToken(principal, null, authorities);
            SecurityContextHolder.getContext().setAuthentication(auth);
        } catch (AppException e) {
            log.debug("Firebase token verification failed: {}", e.getMessage());
            SecurityContextHolder.clearContext();
        }

        filterChain.doFilter(request, response);
    }

    private Role resolveRole(String uid) {
        try {
            var user = userService.getByUid(uid);
            if (Boolean.FALSE.equals(user.getIsActive())) {
                throw new AppException(ErrorCode.USER_DISABLED);
            }
            return user.getRole();
        } catch (AppException e) {
            if (e.getErrorCode() != ErrorCode.USER_NOT_FOUND) {
                throw e;
            }
            // User not in DB - default to STUDENT (first-time login)
            log.info("User {} not found in DB, defaulting to STUDENT", uid);
            return Role.STUDENT;
        }
    }
}
