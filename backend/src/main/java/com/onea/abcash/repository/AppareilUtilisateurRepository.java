package com.onea.abcash.repository;

import com.onea.abcash.domain.AppareilUtilisateur;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface AppareilUtilisateurRepository extends JpaRepository<AppareilUtilisateur, UUID> {

    Optional<AppareilUtilisateur> findByJetonNotification(String jetonNotification);

    List<AppareilUtilisateur> findByIdUtilisateurAndEstActifTrue(UUID idUtilisateur);
}
