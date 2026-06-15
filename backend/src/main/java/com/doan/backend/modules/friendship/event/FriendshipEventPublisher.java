package com.doan.backend.modules.friendship.event;

import com.doan.backend.modules.friendship.entity.FriendshipEntity;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@RequiredArgsConstructor
public class FriendshipEventPublisher {

    private final ApplicationEventPublisher eventPublisher;

    public void publishRequestReceived(FriendshipEntity entity) {
        eventPublisher.publishEvent(new FriendRequestReceivedEvent(
                this, entity.getId(), entity.getSenderId(), entity.getReceiverId()));
        log.debug("Published FriendRequestReceivedEvent friendship={}", entity.getId());
    }
}
