package com.onea.abcash.repository;

import com.onea.abcash.domain.Commande;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface CommandeRepository extends JpaRepository<Commande, UUID> {

    java.util.List<Commande> findByIdUtilisateur(UUID idUtilisateur);
}
