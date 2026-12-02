package com.onea.abcash.repository;

import com.onea.abcash.domain.NotificationUtilisateur;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface NotificationUtilisateurRepository extends JpaRepository<NotificationUtilisateur, UUID> {

    List<NotificationUtilisateur> findByIdUtilisateurAndEstEnvoyeeFalse(UUID idUtilisateur);

    List<NotificationUtilisateur> findByIdUtilisateur(UUID idUtilisateur);
}
