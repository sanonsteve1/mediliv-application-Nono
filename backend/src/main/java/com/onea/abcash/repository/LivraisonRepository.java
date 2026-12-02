package com.onea.abcash.repository;

import com.onea.abcash.domain.Livraison;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface LivraisonRepository extends JpaRepository<Livraison, UUID> {

    Optional<Livraison> findByIdCommande(UUID idCommande);
}
