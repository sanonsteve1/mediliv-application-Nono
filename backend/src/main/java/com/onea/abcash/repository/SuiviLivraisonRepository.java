package com.onea.abcash.repository;

import com.onea.abcash.domain.SuiviLivraison;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface SuiviLivraisonRepository extends JpaRepository<SuiviLivraison, UUID> {
}
