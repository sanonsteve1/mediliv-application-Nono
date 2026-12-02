package com.onea.abcash.repository;

import com.onea.abcash.domain.ImageProduit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface ImageProduitRepository extends JpaRepository<ImageProduit, UUID> {

    List<ImageProduit> findByIdProduitOrderByOrdreAffichageAsc(UUID idProduit);

    Optional<ImageProduit> findFirstByIdProduitAndEstPrincipaleTrue(UUID idProduit);
}
