package com.onea.abcash.repository;

import com.onea.abcash.domain.RendezVous;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface RendezVousRepository extends JpaRepository<RendezVous, UUID> {

    boolean existsByIdSpecialisteAndDateRendezVousAndHeureDebut(UUID idSpecialiste, java.time.LocalDate dateRendezVous, java.time.LocalTime heureDebut);
}
