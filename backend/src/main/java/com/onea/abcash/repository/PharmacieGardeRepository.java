package com.onea.abcash.repository;

import com.onea.abcash.domain.PharmacieGarde;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface PharmacieGardeRepository extends JpaRepository<PharmacieGarde, UUID> {
}
