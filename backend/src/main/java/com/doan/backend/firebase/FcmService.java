package com.doan.backend.firebase;

import com.google.firebase.messaging.BatchResponse;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.MulticastMessage;
import com.google.firebase.messaging.Notification;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.List;
import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class FcmService {

    private final FirebaseMessaging firebaseMessaging;

    public String sendToToken(String fcmToken, String title, String body, Map<String, String> data) {
        if (fcmToken == null || fcmToken.isBlank()) {
            log.debug("Skip FCM send — empty token");
            return null;
        }
        Message.Builder msg = Message.builder()
                .setToken(fcmToken)
                .setNotification(Notification.builder().setTitle(title).setBody(body).build());
        if (data != null) {
            msg.putAllData(data);
        }
        try {
            return firebaseMessaging.send(msg.build());
        } catch (FirebaseMessagingException e) {
            log.warn("FCM send failed token={} err={}", fcmToken, e.getMessage());
            return null;
        }
    }

    public int sendToTokens(Collection<String> tokens, String title, String body, Map<String, String> data) {
        if (tokens == null || tokens.isEmpty()) {
            return 0;
        }
        List<String> clean = tokens.stream()
                .filter(t -> t != null && !t.isBlank())
                .distinct()
                .toList();
        if (clean.isEmpty()) {
            return 0;
        }
        MulticastMessage.Builder msg = MulticastMessage.builder()
                .addAllTokens(clean)
                .setNotification(Notification.builder().setTitle(title).setBody(body).build());
        if (data != null) {
            msg.putAllData(data);
        }
        try {
            BatchResponse resp = firebaseMessaging.sendEachForMulticast(msg.build());
            if (resp.getFailureCount() > 0) {
                log.warn("FCM multicast partial fail: success={} fail={}",
                        resp.getSuccessCount(), resp.getFailureCount());
            }
            return resp.getSuccessCount();
        } catch (FirebaseMessagingException e) {
            log.warn("FCM multicast send failed tokens={} err={}", clean.size(), e.getMessage());
            return 0;
        }
    }
}
