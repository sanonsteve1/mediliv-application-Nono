package com.onea.abcash.service;

import com.onea.abcash.presentation.dto.RealtimeEventDto;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;

import java.time.OffsetDateTime;
import java.util.UUID;

@Service
public class RealtimePublisher {

    private final SimpMessagingTemplate messagingTemplate;

    public RealtimePublisher(SimpMessagingTemplate messagingTemplate) {
        this.messagingTemplate = messagingTemplate;
    }

    public void utilisateur(UUID idUtilisateur, String type) {
        if (idUtilisateur == null || type == null || type.isBlank()) {
            return;
        }
        messagingTemplate.convertAndSend("/topic/user/" + idUtilisateur, evenement(type));
    }

    public void livreur(String type) {
        if (type == null || type.isBlank()) {
            return;
        }
        messagingTemplate.convertAndSend("/topic/employe", evenement(type));
    }

    public void admin(String type) {
        if (type == null || type.isBlank()) {
            return;
        }
        messagingTemplate.convertAndSend("/topic/admin", evenement(type));
    }

    private RealtimeEventDto evenement(String type) {
        RealtimeEventDto dto = new RealtimeEventDto();
        dto.setType(type);
        dto.setAt(OffsetDateTime.now().toString());
        return dto;
    }
}