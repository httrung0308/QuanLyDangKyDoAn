package com.doan.backend.config;

import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.messaging.FirebaseMessaging;
import org.mockito.Mockito;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

@TestConfiguration
public class FirebaseTestConfig {

    @Bean
    @Primary
    public FirebaseAuth firebaseAuthMock() {
        return Mockito.mock(FirebaseAuth.class);
    }

    @Bean
    @Primary
    public FirebaseMessaging firebaseMessagingMock() {
        return Mockito.mock(FirebaseMessaging.class);
    }
}