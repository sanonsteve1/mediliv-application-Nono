package com.onea.abcash.repository;

import com.onea.abcash.domain.StockProduit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;
import java.util.Optional;

@Repository
public interface StockProduitRepository extends JpaRepository<StockProduit, UUID> {

    Optional<StockProduit> findByIdProduitAndIdPointVente(UUID idProduit, UUID idPointVente);
}
