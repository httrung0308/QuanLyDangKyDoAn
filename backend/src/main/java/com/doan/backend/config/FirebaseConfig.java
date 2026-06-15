package com.doan.backend.config;

import com.doan.backend.common.exception.AppException;
import com.doan.backend.common.exception.ErrorCode;
import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.messaging.FirebaseMessaging;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.io.FileInputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

@Slf4j
@Configuration
@ConditionalOnProperty(name = "firebase.enabled", havingValue = "true", matchIfMissing = true)
public class FirebaseConfig {

    @Value("${firebase.service-account-path}")
    private String serviceAccountPath;

    @Bean
    public FirebaseApp firebaseApp() {
        try {
            Path keyPath = Path.of(serviceAccountPath);
            if (!Files.exists(keyPath)) {
                throw new AppException(
                        ErrorCode.FIREBASE_INIT_FAILED,
                        "Firebase service-account file not found at: " + keyPath.toAbsolutePath());
            }

            if (!FirebaseApp.getApps().isEmpty()) {
                return FirebaseApp.getInstance();
            }

            try (FileInputStream stream = new FileInputStream(keyPath.toFile())) {
                FirebaseOptions options = FirebaseOptions.builder()
                        .setCredentials(GoogleCredentials.fromStream(stream))
                        .build();
                FirebaseApp app = FirebaseApp.initializeApp(options);
                log.info("FirebaseApp initialized from {}", keyPath.toAbsolutePath());
                return app;
            }
        } catch (IOException e) {
            throw new AppException(ErrorCode.FIREBASE_INIT_FAILED, e.getMessage(), e);
        }
    }

    @Bean
    public FirebaseAuth firebaseAuth(FirebaseApp app) {
        return FirebaseAuth.getInstance(app);
    }

    @Bean
    public FirebaseMessaging firebaseMessaging(FirebaseApp app) {
        return FirebaseMessaging.getInstance(app);
    }
}
