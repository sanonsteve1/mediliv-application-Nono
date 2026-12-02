package com.onea.abcash.repository;

import com.onea.abcash.domain.CompteFidelite;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface CompteFideliteRepository extends JpaRepository<CompteFidelite, UUID> {

    java.util.List<CompteFidelite> findByIdUtilisateur(UUID idUtilisateur);
}
