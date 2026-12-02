package com.onea.abcash.service.onpbf;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class OnpbfSyncScheduler {

    private static final Logger log = LoggerFactory.getLogger(OnpbfSyncScheduler.class);

    private final OnpbfSyncService syncService;

    public OnpbfSyncScheduler(OnpbfSyncService syncService) {
        this.syncService = syncService;
    }

    @Scheduled(cron = "${mediliv.onpbf.sync-cron:0 15 6 * * *}", zone = "${mediliv.onpbf.zone:Africa/Ouagadougou}")
    public void chaqueJour() {
        executer();
    }

    @EventListener(ApplicationReadyEvent.class)
    public void auDemarrage() {
        Thread fil = new Thread(this::executer, "onpbf-sync");
        fil.setDaemon(true);
        fil.start();
    }

    private void executer() {
        try {
            var resultat = syncService.synchroniser();
            log.info("Synchronisation des pharmacies de garde : {} créées, {} gardes, {}",
                    resultat.getPharmaciesCreees(), resultat.getGardesCreees(), resultat.getMessage());
        } catch (RuntimeException ex) {
            log.warn("Synchronisation des pharmacies de garde impossible : {}", ex.getMessage());
        }
    }
}
