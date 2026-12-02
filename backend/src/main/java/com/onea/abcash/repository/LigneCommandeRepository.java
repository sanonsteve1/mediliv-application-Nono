package com.onea.abcash.repository;

import com.onea.abcash.domain.LigneCommande;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface LigneCommandeRepository extends JpaRepository<LigneCommande, UUID> {

    List<LigneCommande> findByIdCommande(UUID idCommande);
}
